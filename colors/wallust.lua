local ok, theme = pcall(dofile, vim.fn.expand("~/.cache/wallust/nvim.lua"))
if not ok then
	vim.cmd.colorscheme("gruvbox-material")
	return
end

vim.cmd.highlight("clear")
vim.o.background = theme.background
require("mini.base16").setup({ palette = theme.palette })
vim.g.colors_name = "wallust"
