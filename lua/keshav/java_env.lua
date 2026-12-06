local M = {}

local uv = vim.uv

-- Cache per-root resolution so opening additional Java buffers is instant
local root_cache = {}
local warned_old_server_jdk = false

local function is_executable(path)
	return path ~= nil and vim.fn.executable(path) == 1
end

local function read_file(path)
	local fd = uv.fs_open(path, "r", 438)
	if not fd then
		return nil
	end
	local stat = uv.fs_fstat(fd)
	if not stat or stat.size == 0 or stat.size > 262144 then
		uv.fs_close(fd)
		return nil
	end
	local data = uv.fs_read(fd, stat.size, 0)
	uv.fs_close(fd)
	return data
end

local function parse_major_version(jdk_home)
	-- Most reliable: parse JAVA_VERSION from `<jdk_home>/release`
	local release = read_file(jdk_home .. "/release")
	if release then
		local ver = release:match('JAVA_VERSION="([^"]+)"')
		if ver then
			local legacy = ver:match("^1%.(%d+)")
			if legacy then
				return tonumber(legacy)
			end
			local modern = ver:match("^(%d+)")
			if modern then
				return tonumber(modern)
			end
		end
	end

	-- Fallback: infer from directory name (e.g. temurin-17.0.12, java-21-openjdk)
	local base = vim.fs.basename(jdk_home)
	local num = base:match("%-?(%d+)[%.%+%-_]") or base:match("%-?(%d+)$")
	return num and tonumber(num) or nil
end

local function execution_env_name(major)
	if major == 8 then
		return "JavaSE-1.8"
	end
	return "JavaSE-" .. tostring(major)
end

local function resolve_jdk_home(dir)
	if is_executable(dir .. "/bin/java") then
		return dir
	end
	if is_executable(dir .. "/Contents/Home/bin/java") then
		return dir .. "/Contents/Home"
	end
	return nil
end

local function mise_java_dir()
	local data_dir = vim.env.MISE_DATA_DIR or ((vim.env.XDG_DATA_HOME or (vim.env.HOME .. "/.local/share")) .. "/mise")
	return data_dir .. "/installs/java"
end

local function scan_jdk_dir(base_dir, source_rank, seen, jdks)
	local handle = uv.fs_scandir(base_dir)
	if not handle then
		return
	end
	while true do
		local name = uv.fs_scandir_next(handle)
		if not name then
			break
		end
		local candidate = base_dir .. "/" .. name
		local home = resolve_jdk_home(candidate)
		if home then
			local real = uv.fs_realpath(home) or home
			if not seen[real] then
				seen[real] = true
				local major = parse_major_version(real)
				if major then
					table.insert(jdks, {
						major = major,
						name = execution_env_name(major),
						path = real,
						source_rank = source_rank, -- lower is preferred (1 = mise, 2 = system)
						dirname = vim.fs.basename(real),
					})
				end
			end
		end
	end
end

--- Discover all installed JDKs (mise first, then system /usr/lib/jvm).
function M.discover_jdks()
	local seen = {}
	local jdks = {}

	scan_jdk_dir(mise_java_dir(), 1, seen, jdks)
	scan_jdk_dir("/usr/lib/jvm", 2, seen, jdks)

	-- Prefer mise over system, then newer version strings for the same major
	table.sort(jdks, function(a, b)
		if a.major ~= b.major then
			return a.major < b.major
		end
		if a.source_rank ~= b.source_rank then
			return a.source_rank < b.source_rank
		end
		return a.dirname > b.dirname
	end)

	return jdks
end

--- Pick the JVM that runs jdtls itself (Eclipse 2026+ / jdtls requires Java 25+).
function M.server_java(jdks)
	local best_25 = nil
	local best_ge_25 = nil
	local highest = nil

	for _, jdk in ipairs(jdks) do
		if not highest or jdk.major > highest.major then
			highest = jdk
		end
		if jdk.major == 25 and not best_25 then
			best_25 = jdk
		end
		if jdk.major >= 25 and (not best_ge_25 or jdk.major < best_ge_25.major) then
			best_ge_25 = jdk
		end
	end

	local chosen = best_25 or best_ge_25
	if chosen then
		return chosen.path .. "/bin/java", chosen.major
	end

	if not warned_old_server_jdk then
		warned_old_server_jdk = true
		vim.schedule(function()
			vim.notify(
				"jdtls requires Java 25+ to run the language server (project can still target Java 11/17/21). Install with: mise install java@temurin-25",
				vim.log.levels.WARN
			)
		end)
	end

	if highest then
		return highest.path .. "/bin/java", highest.major
	end

	local fallback = vim.fn.exepath("java")
	return (fallback ~= "" and fallback or "java"), nil
end

--- Query mise for the active JDK(s) in `root_dir`.
--- Returns `jdk_home, is_local_config` (or nil if mise has no installed Java).
local function mise_project_java(root_dir)
	if vim.fn.executable("mise") ~= 1 then
		return nil, false
	end

	local result = vim.system({ "mise", "ls", "--current", "--json", "java" }, {
		cwd = root_dir,
		text = true,
	}):wait(2000)

	if result.code ~= 0 or not result.stdout or result.stdout == "" then
		return nil, false
	end

	local ok, entries = pcall(vim.json.decode, result.stdout)
	if not ok or type(entries) ~= "table" then
		return nil, false
	end

	local global_mise_dir = (vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config")) .. "/mise"
	local global_real = uv.fs_realpath(global_mise_dir) or global_mise_dir

	for _, entry in ipairs(entries) do
		if entry.installed and entry.install_path then
			local home = resolve_jdk_home(entry.install_path)
			if home then
				local real = uv.fs_realpath(home) or home
				local src_path = entry.source and entry.source.path or ""
				local src_real = (src_path ~= "" and (uv.fs_realpath(src_path) or src_path)) or ""
				local is_local = src_real ~= "" and not vim.startswith(src_real, global_real .. "/")
				return real, is_local
			end
		end
	end

	return nil, false
end

--- Lightweight sniff of Gradle / Maven build files for target Java major version.
local function sniff_build_java_version(root_dir)
	for _, filename in ipairs({ "build.gradle.kts", "build.gradle" }) do
		local content = read_file(root_dir .. "/" .. filename)
		if content then
			local v = content:match("JavaLanguageVersion%.of%(%s*(%d+)%s*%)")
				or content:match("VERSION_(%d+)")
				or content:match("sourceCompatibility%s*=%s*['\"]?1?%.?(%d+)['\"]?")
				or content:match("jvmTarget%s*=%s*['\"]1?%.?(%d+)['\"]")
			if v then
				return tonumber(v)
			end
		end
	end

	local pom = read_file(root_dir .. "/pom.xml")
	if pom then
		local v = pom:match("<java%.version>%s*1?%.?(%d+)%s*</java%.version>")
			or pom:match("<maven%.compiler%.release>%s*(%d+)%s*</maven%.compiler%.release>")
			or pom:match("<maven%.compiler%.source>%s*1?%.?(%d+)%s*</maven%.compiler%.source>")
		if v then
			return tonumber(v)
		end
	end

	return nil
end

--- Find the project root for any Java buffer (handles Gradle multi-module & bare folders).
function M.find_root(bufnr)
	local name = vim.api.nvim_buf_get_name(bufnr)
	local start = (name ~= "" and name) or vim.fn.getcwd()

	-- Tier 1: multi-module Gradle / wrapper root
	local root = vim.fs.root(start, {
		"settings.gradle.kts",
		"settings.gradle",
		"gradlew",
		"mvnw",
	})
	if root then
		return root
	end

	-- Tier 2: single-module build / VCS / mise root
	root = vim.fs.root(start, {
		"build.gradle.kts",
		"build.gradle",
		"pom.xml",
		".git",
		"mise.toml",
		".mise.toml",
	})
	if root then
		return root
	end

	-- Tier 3: arbitrary folder or scratch file
	return (name ~= "" and vim.fs.dirname(name)) or vim.fn.getcwd()
end

local function glob_jars(pattern)
	local matches = vim.fn.glob(pattern, true, true)
	if type(matches) ~= "table" then
		return {}
	end
	return matches
end

local function collect_bundles(mason_root, root_dir)
	local bundles = {}
	local has_debug = false
	local has_test = false

	-- 1. java-debug-adapter (required for DAP + java-test)
	local debug_jars = {}
	for _, pattern in ipairs({
		mason_root .. "/share/java-debug-adapter/com.microsoft.java.debug.plugin*.jar",
		mason_root .. "/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin*.jar",
	}) do
		debug_jars = glob_jars(pattern)
		if #debug_jars > 0 then
			break
		end
	end
	if #debug_jars > 0 then
		has_debug = true
		table.insert(bundles, debug_jars[1])
	end

	-- 2. java-test (JUnit / TestNG runner at cursor)
	local excluded_test_jars = {
		["com.microsoft.java.test.runner-jar-with-dependencies.jar"] = true,
		["jacocoagent.jar"] = true,
	}
	local test_jars = {}
	for _, pattern in ipairs({
		mason_root .. "/share/java-test/*.jar",
		mason_root .. "/packages/java-test/extension/server/*.jar",
	}) do
		test_jars = glob_jars(pattern)
		if #test_jars > 0 then
			break
		end
	end
	for _, jar in ipairs(test_jars) do
		if not excluded_test_jars[vim.fs.basename(jar)] then
			has_test = true
			table.insert(bundles, jar)
		end
	end

	-- 3. Spring Boot jdtls extension jars (only in Spring Boot projects)
	local is_spring = false
	local ok_sb_util, sb_util = pcall(require, "spring_boot.util")
	if ok_sb_util and sb_util.has_spring_boot_dependency then
		local ok_check, detected = pcall(sb_util.has_spring_boot_dependency, root_dir)
		is_spring = ok_check and detected == true
	end
	if is_spring then
		local ok_sb, spring_boot = pcall(require, "spring_boot")
		if ok_sb and spring_boot.java_extensions then
			local ok_ext, exts = pcall(spring_boot.java_extensions)
			if ok_ext and type(exts) == "table" then
				vim.list_extend(bundles, exts)
			end
		end
	end

	return bundles, has_debug, has_test, is_spring
end

function M.server_java_bin()
	local bin = M.server_java(M.discover_jdks())
	return bin
end

--- Resolve all jdtls environment details for `root_dir` (cached).
function M.resolve(root_dir)
	if root_cache[root_dir] then
		return root_cache[root_dir]
	end

	local jdks = M.discover_jdks()
	local server_java_bin = M.server_java(jdks)

	-- Deduplicate one best JDK per major version for jdtls `configuration.runtimes`
	local by_major = {}
	for _, jdk in ipairs(jdks) do
		if not by_major[jdk.major] then
			by_major[jdk.major] = jdk
		end
	end

	-- Determine active project JDK (for Gradle Tooling API & default runtime)
	local mise_home, is_local = mise_project_java(root_dir)
	local project_home = nil
	local project_major = nil

	if mise_home and is_local then
		project_home = mise_home
		project_major = parse_major_version(mise_home)
	else
		local sniffed = sniff_build_java_version(root_dir)
		if sniffed and by_major[sniffed] then
			project_home = by_major[sniffed].path
			project_major = sniffed
		elseif mise_home then
			project_home = mise_home
			project_major = parse_major_version(mise_home)
		elseif by_major[21] then
			project_home = by_major[21].path
			project_major = 21
		elseif jdks[#jdks] then
			project_home = jdks[#jdks].path
			project_major = jdks[#jdks].major
		end
	end

	-- Ensure the resolved project_home is represented in runtimes
	if project_home and project_major then
		by_major[project_major] = {
			major = project_major,
			name = execution_env_name(project_major),
			path = project_home,
		}
	end

	local runtimes = {}
	local majors = vim.tbl_keys(by_major)
	table.sort(majors)
	for _, major in ipairs(majors) do
		local jdk = by_major[major]
		local entry = {
			name = jdk.name,
			path = jdk.path,
		}
		if project_major and major == project_major then
			entry.default = true
		end
		table.insert(runtimes, entry)
	end

	-- Collision-free persistent workspace cache (jdtls wrapper only hashes basename(cwd))
	local hash = vim.fn.sha256(root_dir):sub(1, 10)
	local project_id = vim.fs.basename(root_dir):gsub("[^%w%._%-]", "_") .. "-" .. hash
	local workspace_dir = vim.fn.stdpath("cache") .. "/jdtls/workspaces/" .. project_id

	-- Resolve jdtls wrapper binary (Mason puts it in mason/bin/jdtls) and optional lombok.jar
	local mason_root = vim.fn.stdpath("data") .. "/mason"
	local mason_jdtls_bin = mason_root .. "/bin/" .. (jit.os == "Windows" and "jdtls.cmd" or "jdtls")
	local jdtls_bin = nil
	if is_executable(mason_jdtls_bin) then
		jdtls_bin = mason_jdtls_bin
	elseif is_executable("jdtls") then
		jdtls_bin = vim.fn.exepath("jdtls")
	end

	local lombok_jar = nil
	for _, candidate in ipairs({
		mason_root .. "/share/jdtls/lombok.jar",
		mason_root .. "/packages/jdtls/lombok.jar",
	}) do
		if uv.fs_stat(candidate) then
			lombok_jar = candidate
			break
		end
	end

	local bundles, has_debug, has_test, is_spring = collect_bundles(mason_root, root_dir)

	local resolved = {
		root_dir = root_dir,
		jdtls_bin = jdtls_bin,
		server_java = server_java_bin,
		project_java_home = project_home,
		project_major = project_major,
		runtimes = runtimes,
		workspace_dir = workspace_dir,
		lombok_jar = lombok_jar,
		bundles = bundles,
		has_debug = has_debug,
		has_test = has_test,
		is_spring = is_spring,
	}

	root_cache[root_dir] = resolved
	return resolved
end

function M.clear_cache(root_dir)
	if root_dir then
		root_cache[root_dir] = nil
	else
		root_cache = {}
	end
end

return M
