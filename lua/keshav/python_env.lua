-- Per-project Python environment detection (uv, mise, pyproject.toml).
--
-- Order for a project root:
--   1. <root>/.venv                       (uv default, `uv sync`)
--   2. `mise env -C <root>`               (custom `_.python.venv` paths, mise-installed Python)
--   3. VIRTUAL_ENV Neovim was started with
-- The result feeds ty (per LSP client) and Neovim's own environment (terminals, :!).

local M = {}

local uv = vim.uv
local is_windows = jit.os == "Windows"
local bin_dir = is_windows and "Scripts" or "bin"
local python_exe = is_windows and "python.exe" or "python"

M.root_markers = {
	"pyproject.toml",
	"uv.lock",
	"mise.toml",
	".mise.toml",
	"setup.py",
	"setup.cfg",
	"requirements.txt",
	".venv",
	".git",
}

-- Captured before we ever touch the environment, so resolution never feeds on itself.
local inherited_venv = vim.env.VIRTUAL_ENV
local cache = {}

local function venv_python(dir)
	local exe = dir and (dir .. "/" .. bin_dir .. "/" .. python_exe)
	if exe and vim.fn.executable(exe) == 1 then
		return exe
	end
end

-- Returns { venv = dir|nil, python = exe, source = string } or nil.
local function from_mise(root)
	if vim.fn.executable("mise") ~= 1 then
		return nil
	end
	local ok, res = pcall(function()
		return vim.system({ "mise", "env", "-C", root, "--json" }, { text = true }):wait(5000)
	end)
	if not ok or res.code ~= 0 or not res.stdout then
		return nil
	end
	local decoded_ok, env = pcall(vim.json.decode, res.stdout)
	if not decoded_ok or type(env) ~= "table" then
		return nil
	end

	local venv = env.VIRTUAL_ENV
	if venv and venv ~= inherited_venv and venv_python(venv) then
		return { venv = venv, python = venv_python(venv), source = "mise venv" }
	end
	-- No venv, but mise may provide the interpreter itself
	for _, dir in ipairs(vim.split(env.PATH or "", is_windows and ";" or ":", { trimempty = true })) do
		if dir:find("/mise/installs/python/", 1, true) then
			local exe = dir .. "/" .. (is_windows and "python.exe" or "python3")
			if vim.fn.executable(exe) == 1 then
				return { python = exe, source = "mise python" }
			end
		end
	end
	if venv and venv_python(venv) then
		return { venv = venv, python = venv_python(venv), source = "mise venv" }
	end
end

--- Resolve the Python environment for a project root (cached).
function M.resolve(root)
	if not root then
		return nil
	end
	root = uv.fs_realpath(root) or root
	if cache[root] ~= nil then
		return cache[root] or nil
	end

	local env
	local dot_venv = root .. "/.venv"
	if venv_python(dot_venv) then
		env = { venv = dot_venv, python = venv_python(dot_venv), source = ".venv" }
	else
		env = from_mise(root)
	end
	if not env and venv_python(inherited_venv) then
		env = { venv = inherited_venv, python = venv_python(inherited_venv), source = "VIRTUAL_ENV" }
	end

	cache[root] = env or false
	return env
end

function M.root(path)
	return vim.fs.root(path, M.root_markers)
end

--- Forget cached results (after creating a venv, `uv sync`, editing mise.toml, ...).
function M.clear_cache()
	cache = {}
end

------------------------------------------------------------------------------
-- Activation of Neovim's own environment (terminals, :!, jobs)
------------------------------------------------------------------------------

local added_path -- the bin dir we prepended, so it can be removed again
local active -- currently activated env

local function deactivate()
	if added_path then
		local sep = is_windows and ";" or ":"
		local parts = vim.split(vim.env.PATH or "", sep, { plain = true })
		for i, p in ipairs(parts) do
			if p == added_path then
				table.remove(parts, i)
				break
			end
		end
		vim.env.PATH = table.concat(parts, sep)
		added_path = nil
	end
	vim.env.VIRTUAL_ENV = inherited_venv
	active = nil
end

--- Activate the environment for `dir` (defaults to cwd). Returns the env or nil.
function M.activate(dir)
	local root = M.root(dir or uv.cwd())
	local env = root and M.resolve(root)
	if active and env and active.python == env.python then
		return env
	end

	deactivate()
	if not env then
		return nil
	end

	local bin = vim.fs.dirname(env.python)
	vim.env.PATH = bin .. (is_windows and ";" or ":") .. (vim.env.PATH or "")
	added_path = bin
	if env.venv then
		vim.env.VIRTUAL_ENV = env.venv
	end
	active = env
	return env
end

function M.active()
	return active
end

function M.setup()
	local group = vim.api.nvim_create_augroup("keshav_python_env", { clear = true })
	vim.api.nvim_create_autocmd({ "VimEnter", "DirChanged" }, {
		group = group,
		callback = function()
			M.activate()
		end,
	})
	if vim.v.vim_did_enter == 1 then
		M.activate()
	end

	vim.api.nvim_create_user_command("PythonEnv", function(opts)
		if opts.args == "refresh" then
			M.clear_cache()
			M.activate()
			for _, client in ipairs(vim.lsp.get_clients({ name = "ty" })) do
				client:stop()
			end
			vim.cmd("edit") -- re-attach ty with the new environment
		end
		local env = M.activate()
		local root = M.root(uv.cwd())
		vim.notify(
			env and ("Python env (%s): %s\nInterpreter: %s\nRoot: %s"):format(
				env.source,
				env.venv or "-",
				env.python,
				root or "-"
			) or ("No project Python environment for " .. (root or uv.cwd())),
			vim.log.levels.INFO,
			{ title = "Python" }
		)
	end, {
		nargs = "?",
		complete = function()
			return { "refresh" }
		end,
		desc = "Show (or `refresh`) the active Python environment",
	})
end

--- LSP config fragment: point ty at the project's interpreter for each client's root.
function M.ty_config()
	return {
		before_init = function(_, config)
			local env = M.resolve(config.root_dir)
			if env then
				config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
					ty = { configuration = { environment = { python = env.venv or env.python } } },
				})
			end
		end,
	}
end

return M
