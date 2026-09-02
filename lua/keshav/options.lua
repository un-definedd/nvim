-- Assign leader key to space
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Speed up context_commentstring loading
vim.g.skip_ts_context_commentstring_module = true

-- If ripgrep installed, use that as a grepper
local fn = vim.fn
if fn.executable("rg") then
	vim.opt.grepprg = "rg --vimgrep --no-heading"
	vim.opt.grepformat = "%f:%l:%c:%m,%f:%l:%m"
	vim.cmd([[autocmd QuickFixCmdPost [^l]* nested cwindow]])
end

-- Set shell based on OS
local is_win = (vim.uv or vim.loop).os_uname().sysname:find("Windows") ~= nil
if is_win then
	local shell
	for _, executable in ipairs({ "nu", "pwsh", "powershell" }) do
		if vim.fn.executable(executable) == 1 then
			shell = executable
			break
		end
	end

	if shell then
		vim.opt.shell = shell
		vim.opt.shellquote = ""
		vim.opt.shellxquote = ""

		if shell == "nu" then
			vim.opt.shellcmdflag = "-c"
			vim.opt.shellredir = "out+err> %s"
			vim.opt.shellpipe = "out+err> %s"
		else
			vim.opt.shelltemp = false
			vim.opt.shellcmdflag =
				"-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();$PSDefaultParameterValues['Out-File:Encoding']='utf8';"
			if shell == "pwsh" then
				vim.opt.shellcmdflag:append("$PSStyle.OutputRendering='PlainText';")
			end
			vim.opt.shellredir = "> %s 2>&1"
			vim.opt.shellpipe = "> %s 2>&1"
		end
	end
else
	vim.opt.shell = os.getenv("SHELL") or "fish"
end

local options = {
	backspace = "indent,eol,start",
	backup = false, -- creates a backup file
	breakindent = true,
	clipboard = "unnamedplus", -- allows neovim to access the system clipboard
	cmdheight = 1, -- more space in the neovim command line for displaying messages
	completeopt = { "menuone", "noselect" }, -- mostly just for cmp
	conceallevel = 0, -- so that `` is visible in markdown files
	confirm = true, -- Confirm to save changes before exiting modified buffer
	cursorline = false, -- highlight the current line
	errorbells = false,
	expandtab = true, -- convert tabs to spaces
	fcs = "eob: ",
	fileencoding = "utf-8",
	foldcolumn = "0", -- set to 1 for getting a toggle button
	foldlevel = 99,
	foldlevelstart = 99,
	foldenable = true,
	fillchars = [[eob: ,fold: ,foldopen:,foldsep: ,foldclose:]],
	formatoptions = "jqlnt",
	grepformat = "%f:%l:%c:%m",
	grepprg = "rg --vimgrep",
	ignorecase = true, -- ignore case in search patterns
	incsearch = true,
	laststatus = 3, -- The value of this option influences when the last window will have a status line
	lazyredraw = false, -- don't redraw while executing macros
	linebreak = true,
	list = false, -- turn this on the see EOL and other stuff like that
	listchars = { tab = "→ ", eol = "¬", trail = "⋅", extends = "❯", precedes = "❮" },
	magic = true, -- for regular expressions
	mouse = "a", -- allow the mouse to be used in neovim
	number = true, -- set numbered lines
	numberwidth = 1, -- set number column width to 2 {default 4}
	pumheight = 10, -- pop up menu height
	relativenumber = true, -- set relative numbered lines
	ruler = false, -- Show the line and column number of the cursor position
	scrolloff = 0,
	shiftround = true,
	shiftwidth = 2, -- the number of spaces inserted for each indentation
	showbreak = "↪",
	showcmd = false, -- Show (partial) command in the last line of the screen.
	showmode = false, -- we don't need to see things like -- INSERT -- anymore
	sidescrolloff = 8,
	signcolumn = "yes", -- always show the sign column, otherwise it would shift the text each time
	smartcase = true, -- smart case
	smartindent = true, -- make indenting smarter again
	splitbelow = true, -- force all horizontal splits to go below current window
	splitright = true, -- force all vertical splits to go to the right of current window
	swapfile = false, -- creates a swapfile
	tabstop = 2, -- insert 2 spaces for a tab
	termguicolors = true, -- set term gui colors (most terminals support this)
	timeoutlen = 1000, -- time to wait for a mapped sequence to complete (in milliseconds)
	title = true,
	titleold = vim.split(os.getenv("SHELL") or "", "/")[3],
	ttyfast = true,
	undofile = true, -- enable persistent undo
	updatetime = 100, -- faster completion (4000ms default)
	visualbell = true,
	wrap = true, -- Wrap lines
	wrapmargin = 8,
	writebackup = false, -- if a file is being edited by another program (or was written to file while editing with another program), it is not allowed to be edited
}

for k, v in pairs(options) do
	vim.opt[k] = v
end
