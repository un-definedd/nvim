-- Wraps the "auto" theme. When transparent.nvim is enabled, drop all backgrounds
-- and move the mode block colors to the text so they stay readable.
local theme = require("lualine.utils.loader").load_theme("auto")

if not vim.g.transparent_enabled then
	return theme
end

for _, mode in pairs(theme) do
	for section, colors in pairs(mode) do
		if section == "a" and colors.bg then
			colors.fg = colors.bg
		end
		colors.bg = "NONE"
	end
end

return theme
