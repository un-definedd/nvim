local function augroup(name)
	return vim.api.nvim_create_augroup("keshav_" .. name, { clear = true })
end
local au = vim.api.nvim_create_autocmd

au("BufWritePost", {
	group = augroup("reload_tmux"),
	pattern = { "*tmux.conf" },
	command = "silent !tmux source-file <afile>",
})

-- reduce yank animation
au("TextYankPost", {
	group = augroup("yank"),
	callback = function()
		vim.hl.on_yank({ higroup = "Visual", timeout = 40 })
	end,
})

-- set some options
local opt_group = augroup("opts")
au("TermOpen", {
	desc = "Unclutter terminal",
	group = opt_group,
	command = "setlocal nonumber norelativenumber scrolloff=0",
})
au("BufEnter", {
	desc = "Don't continue comments on new lines",
	group = opt_group,
	callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
	end,
})

-- Trim trailing whitespace, except in markdown where two trailing spaces are a line break
au("BufWritePre", {
	group = augroup("trim_whitespace"),
	callback = function(args)
		if vim.bo[args.buf].filetype == "markdown" then
			return
		end
		local view = vim.fn.winsaveview()
		vim.cmd([[keeppatterns %s/\s\+$//e]])
		vim.fn.winrestview(view)
	end,
})

-- Open the quickfix window after :grep, :make, etc.
au("QuickFixCmdPost", {
	group = augroup("quickfix"),
	pattern = { "[^l]*" },
	nested = true,
	command = "cwindow",
})

local wallust_dir = vim.fn.expand("~/.cache/wallust")
local wallust_watch = vim.uv.new_fs_event()
local wallust_timer = vim.uv.new_timer()
if wallust_watch and wallust_timer and vim.uv.fs_stat(wallust_dir) then
	wallust_watch:start(wallust_dir, {}, function(_, file)
		if file ~= "nvim.lua" then
			return
		end
		wallust_timer:start(50, 0, vim.schedule_wrap(function()
			if vim.g.colors_name == "wallust" then
				vim.cmd.colorscheme("wallust")
			end
		end))
	end)
end
