-- Assign leader key to space
vim.g.mapleader = " "

-- Rex forwards OSC 52 clipboard writes from remote panes to its client.
-- WSL remote sessions do not expose a local clipboard provider to Neovim.
if vim.env.TERM == "xterm-rex" then
	vim.g.clipboard = "osc52"
end
vim.g.maplocalleader = " "

if jit.os == "Windows" or vim.o.shell:find("nu$") then
	require("keshav.windows")
end

local options = {
	breakindent = true,
	clipboard = "unnamedplus", -- allows neovim to access the system clipboard
	completeopt = { "menuone", "noselect" }, -- mostly just for cmp
	confirm = true, -- Confirm to save changes before exiting modified buffer
	expandtab = true, -- convert tabs to spaces
	fileencoding = "utf-8",
	foldlevel = 99,
	foldlevelstart = 99,
	fillchars = [[eob: ,fold: ,foldopen:,foldsep: ,foldclose:]],
	formatoptions = "jqlnt",
	grepformat = "%f:%l:%c:%m",
	grepprg = "rg --vimgrep",
	ignorecase = true, -- ignore case in search patterns
	laststatus = 3, -- The value of this option influences when the last window will have a status line
	linebreak = true,
	listchars = { tab = "→ ", eol = "¬", trail = "⋅", extends = "❯", precedes = "❮" },
	mouse = "a", -- allow the mouse to be used in neovim
	number = true, -- set numbered lines
	numberwidth = 1, -- set number column width to 2 {default 4}
	pumheight = 10, -- pop up menu height
	relativenumber = true, -- set relative numbered lines
	ruler = false, -- Show the line and column number of the cursor position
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
	title = true,
	titleold = vim.fs.basename(vim.env.SHELL or ""),
	undofile = true, -- enable persistent undo
	updatetime = 100, -- faster completion (4000ms default)
	visualbell = true,
	writebackup = false, -- if a file is being edited by another program (or was written to file while editing with another program), it is not allowed to be edited
}

for k, v in pairs(options) do
	vim.opt[k] = v
end
