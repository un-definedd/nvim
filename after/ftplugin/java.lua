-- Standard 4-space Java defaults (vim-sleuth still overrides per file when needed)
vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4

local ok, jdtls = pcall(require, "jdtls")
if not ok then
	return
end

local java_env = require("keshav.java_env")
local root_dir = java_env.find_root(0)
local env = java_env.resolve(root_dir)

-- Expose detected JDK version for statusline / diagnostics
vim.b.java_jdk_major = env.project_major

if not env.jdtls_bin then
	vim.notify(
		"jdtls is not installed yet. Run :MasonInstall jdtls (or wait for mason-tool-installer) and reopen this file.",
		vim.log.levels.WARN
	)
	return
end

local cmd = {
	env.jdtls_bin,
	"--java-executable=" .. env.server_java,
	"--jvm-arg=-Dlog.protocol=true",
	"--jvm-arg=-Dlog.level=WARN",
	"--jvm-arg=-Xms256m",
	"--jvm-arg=-Xmx2G",
	"--jvm-arg=-XX:+UseG1GC",
	"--jvm-arg=-XX:+UseStringDeduplication",
	"--jvm-arg=-Dsun.zip.disableMemoryMapping=true",
	"--jvm-arg=-Xshare:auto",
}

if env.lombok_jar then
	table.insert(cmd, "--jvm-arg=-javaagent:" .. env.lombok_jar)
end

vim.list_extend(cmd, {
	"-data",
	env.workspace_dir,
})

local extended_capabilities = jdtls.extendedClientCapabilities
extended_capabilities.resolveAdditionalTextEditsSupport = true

local capabilities = vim.lsp.protocol.make_client_capabilities()
local ok_cmp, cmp_lsp = pcall(require, "cmp_nvim_lsp")
if ok_cmp then
	capabilities = vim.tbl_deep_extend("force", capabilities, cmp_lsp.default_capabilities())
end

local gradle_settings = {
	enabled = true,
	wrapper = { enabled = true },
	annotationProcessing = { enabled = true },
}
if env.project_java_home then
	gradle_settings.java = { home = env.project_java_home }
end
if #env.runtimes > 0 then
	local jdk_paths = vim.tbl_map(function(r)
		return r.path
	end, env.runtimes)
	gradle_settings.arguments = {
		"-Porg.gradle.java.installations.paths=" .. table.concat(jdk_paths, ","),
		"-Porg.gradle.java.installations.auto-detect=true",
	}
end

local java_settings = {
	java = {
		eclipse = { downloadSources = true },
		maven = { downloadSources = true },
		autobuild = { enabled = true },
		signatureHelp = { enabled = true },
		contentProvider = { preferred = "fernflower" },
		implementationsCodeLens = { enabled = false },
		referencesCodeLens = { enabled = false },
		references = { includeDecompiledSources = true },
		inlayHints = { parameterNames = { enabled = "literals" } },
		configuration = {
			updateBuildConfiguration = "interactive",
			runtimes = env.runtimes,
		},
		import = {
			gradle = gradle_settings,
			maven = { enabled = true },
			exclusions = {
				"**/node_modules/**",
				"**/.metadata/**",
				"**/archetype-resources/**",
				"**/META-INF/maven/**",
				"**/.gradle/**",
				"**/.git/**",
			},
		},
		completion = {
			favoriteStaticMembers = {
				"org.junit.jupiter.api.Assertions.*",
				"org.junit.Assert.*",
				"org.mockito.Mockito.*",
				"org.assertj.core.api.Assertions.*",
				"java.util.Objects.requireNonNull",
				"java.util.Objects.requireNonNullElse",
				"java.util.Collections.*",
			},
			filteredTypes = {
				"com.sun.*",
				"io.micrometer.shaded.*",
				"java.awt.*",
				"jdk.*",
				"sun.*",
				"org.graalvm.*",
			},
			importOrder = {
				"java",
				"javax",
				"com",
				"org",
			},
		},
		sources = {
			organizeImports = {
				starThreshold = 9999,
				staticStarThreshold = 9999,
			},
		},
		codeGeneration = {
			toString = {
				template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
			},
			useBlocks = true,
		},
	},
}

local config = {
	cmd = cmd,
	root_dir = root_dir,
	capabilities = capabilities,
	init_options = {
		bundles = env.bundles,
		settings = java_settings,
		extendedClientCapabilities = extended_capabilities,
	},
	settings = java_settings,
	on_attach = function(_, bufnr)
		local function map(mode, lhs, rhs, desc)
			vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, silent = true })
		end

		map("n", "<leader>jo", jdtls.organize_imports, "Java organize imports")
		map("n", "<leader>ju", jdtls.update_project_config, "Java update Gradle/Maven config")
		map("n", "<leader>jv", jdtls.extract_variable, "Java extract variable")
		map("x", "<leader>jv", function()
			jdtls.extract_variable(true)
		end, "Java extract variable")
		map("n", "<leader>jc", jdtls.extract_constant, "Java extract constant")
		map("x", "<leader>jc", function()
			jdtls.extract_constant(true)
		end, "Java extract constant")
		map("x", "<leader>jm", function()
			jdtls.extract_method(true)
		end, "Java extract method")
		if env.has_debug and env.has_test then
			map("n", "<leader>jt", jdtls.test_class, "Java test class")
			map("n", "<leader>jn", jdtls.test_nearest_method, "Java test nearest method")
		end
		if env.is_spring then
			map("n", "<leader>js", "<cmd>SpringBoot<cr>", "Spring Boot symbols")
		end
		map("n", "<leader>ji", function()
			vim.notify(
				string.format(
					"Root: %s\nProject JDK: %s\nServer JVM: %s\nRuntimes: %s\nBundles: debug=%s test=%s spring=%s (%d jars)",
					env.root_dir,
					env.project_java_home or "default",
					env.server_java,
					table.concat(
						vim.tbl_map(function(r)
							return r.name .. (r.default and " *" or "")
						end, env.runtimes),
						", "
					),
					tostring(env.has_debug),
					tostring(env.has_test),
					tostring(env.is_spring),
					#env.bundles
				),
				vim.log.levels.INFO,
				{ title = "Java Environment" }
			)
		end, "Java environment info")
	end,
}

jdtls.start_or_attach(config, {
	dap = env.has_debug and { hotcodereplace = "auto" } or nil,
})
