local keymap = vim.keymap.set
local opts = { silent = true }

local function nmap(key, map)
	keymap("n", key, map, opts)
end

local function lnmap(key, map)
	keymap("n", "<leader>" .. key, map, opts)
end

local function vmap(key, map)
	keymap("x", key, map, opts) -- not "v": that includes select mode, where snippet placeholders are typed over
end

local function imap(key, map)
	keymap("i", key, map, opts)
end

-- move lines up and down
vmap("J", ":m '>+1<CR>gv=gv")
vmap("K", ":m '<-2<CR>gv=gv")

-- move by line on the screen rather than by line in the file
keymap({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
keymap({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

-- Center cursor
nmap("<C-u>", "<C-u>zz")
nmap("<C-d>", "<C-d>zz")
nmap("n", "nzz")
nmap("N", "Nzz")
nmap("*", "*zz")
nmap("#", "#zz")
nmap("g*", "g*zz")
nmap("g#", "g#zz")

-- source file
nmap("<leader><leader>", ":so<CR>")

-- Fix issues with multi line insert and <C-c>
imap("<C-c>", "<ESC>")

-- save file
keymap({ "i", "v", "n", "s" }, "<C-s>", "<ESC>:w<CR>", opts)
lnmap("w", ":w<CR>")

-- Don't go to next char after ~
nmap("~", "~h")

-- some shortcuts for copy/paste
nmap("dp", ":m .+1<CR>")
nmap("dP", ":m .-2<CR>")
nmap("yp", "yyp")
nmap("yP", "yyP")

-- paste and delete register stuff
vmap("p", "P")
vmap("<leader>d", '"_d')
nmap("Y", "0y$")
-- Do not copy on x
nmap("x", '"_x')

-- Increment/decrement
-- remap so boole.nvim's <C-a>/<C-x> handle these too
keymap("n", "+", "<C-a>", { remap = true, silent = true })
keymap("n", "-", "<C-x>", { remap = true, silent = true })

-- set Shift+u as redo
nmap("<S-u>", "<C-r>")

-- Clear search with <ESC>
lnmap("h", ":noh<CR>")
nmap("<ESC>", ":noh<CR>")

-- better indenting
vmap("<", "<gv")
vmap(">", ">gv")

-- Search for word under cursor
keymap({ "n", "x" }, "gw", "*N", opts)

-- remap ^ and $
keymap({ "n", "x", "o" }, "gh", "^", opts)
keymap({ "n", "x", "o" }, "gl", "$", opts)

-- quit
nmap("<C-q>", ":qa<CR>")
lnmap("Q", ":q<CR>")

-- Make current file executable
lnmap("x", ":!chmod +x %<CR>")

-- Sort lines
vmap("f", ":sort<CR>")

lnmap("v", ":vsp<CR>")
lnmap("V", ":sp<CR>")

-- save without formatting
lnmap("W", ":noautocmd w<CR>")

-- Traverse diagnostics
nmap("[d", function()
	vim.diagnostic.jump({ count = 1, float = true })
end)
nmap("]d", function()
	vim.diagnostic.jump({ count = -1, float = true })
end)
