local function is_socket(path)
	local stat = vim.uv.fs_stat(path)
	return stat ~= nil and stat.type == "socket"
end

local function has_wayland_tools()
	return vim.fn.executable("wl-copy") == 1 and vim.fn.executable("wl-paste") == 1
end

local function has_wayland()
	local display = vim.env.WAYLAND_DISPLAY
	if not display or display == "" then
		return false
	end
	local socket = display:sub(1, 1) == "/" and display or ((vim.env.XDG_RUNTIME_DIR or "") .. "/" .. display)
	return is_socket(socket) and has_wayland_tools()
end

local function has_x11()
	local display = vim.env.DISPLAY
	if not display or display == "" then
		return false
	end
	return vim.fn.executable("xclip") == 1 or vim.fn.executable("xsel") == 1
end

local function setup_wslg_wayland()
	if not has_wayland_tools() then
		return false
	end

	if not has_wayland() then
		local runtime_dir = vim.env.XDG_RUNTIME_DIR
		if not runtime_dir or runtime_dir == "" then
			runtime_dir = "/run/user/" .. vim.uv.getuid()
		end
		if is_socket(runtime_dir .. "/wayland-0") then
			vim.env.XDG_RUNTIME_DIR = runtime_dir
			vim.env.WAYLAND_DISPLAY = "wayland-0"
		elseif is_socket("/mnt/wslg/runtime-dir/wayland-0") then
			vim.env.WAYLAND_DISPLAY = "/mnt/wslg/runtime-dir/wayland-0"
		else
			return false
		end
	end

	local function wslg_paste(primary)
		local cmd = primary and { "wl-paste", "--no-newline", "--primary" } or { "wl-paste", "--no-newline" }
		return function()
			local res = vim.system(cmd, { text = true }):wait(2000)
			if res.code ~= 0 or not res.stdout or res.stdout == "" then
				return {}
			end
			return vim.split(res.stdout:gsub("\r", ""), "\n", { plain = true })
		end
	end

	vim.g.clipboard = {
		name = "wslg-wayland",
		copy = {
			["+"] = { "wl-copy", "--type", "text/plain" },
			["*"] = { "wl-copy", "--primary", "--type", "text/plain" },
		},
		paste = {
			["+"] = wslg_paste(false),
			["*"] = wslg_paste(true),
		},
		cache_enabled = 1,
	}
	return true
end

local function setup_osc52_write_only()
	local osc52 = require("vim.ui.clipboard.osc52")
	local cache = {
		["+"] = { {}, "v" },
		["*"] = { {}, "v" },
	}

	local function copy(reg)
		local writer = osc52.copy(reg)
		return function(lines, regtype)
			cache[reg] = { lines, regtype }
			writer(lines, regtype)
		end
	end

	local function paste(reg)
		return function()
			return cache[reg]
		end
	end

	vim.g.clipboard = {
		name = "osc52-write-only",
		copy = {
			["+"] = copy("+"),
			["*"] = copy("*"),
		},
		paste = {
			["+"] = paste("+"),
			["*"] = paste("*"),
		},
		cache_enabled = 0,
	}
end

local is_rex = vim.env.TERM == "xterm-rex" or (vim.env.REX_SESSION ~= nil and vim.env.REX_SESSION ~= "")

if vim.fn.has("wsl") == 1 then
	if vim.fn.executable("win32yank.exe") == 1 then
		vim.g.clipboard = "win32yank"
	elseif not setup_wslg_wayland() and is_rex then
		setup_osc52_write_only()
	end
elseif is_rex and jit.os ~= "Windows" and vim.fn.has("mac") == 0 and not has_wayland() and not has_x11() then
	-- Rex forwards OSC 52 writes to the client, but does not answer OSC 52 reads.
	-- Using osc52.paste with clipboard=unnamedplus hangs every paste for 10s.
	setup_osc52_write_only()
end
