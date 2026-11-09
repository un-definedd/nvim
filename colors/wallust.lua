local ok, theme = pcall(dofile, vim.fn.expand("~/.cache/wallust/nvim.lua"))
if not ok or not theme.colors then
	vim.cmd.colorscheme("gruvbox-material")
	return
end

vim.o.background = theme.background
require("aether").load({
	name = "wallust",
	transparent = vim.g.transparent_enabled ~= false,
	colors = theme.colors,
	on_colors = function(c)
		c.border = theme.border or c.border
	end,
})
