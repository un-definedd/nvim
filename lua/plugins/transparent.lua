return {
	{
		"xiyaowong/transparent.nvim",
		lazy = false,
		keys = {
			{ "<leader>tt", "<cmd>TransparentToggle<CR>", desc = "Toggle transparency" },
		},
		config = function()
			local transparent = require("transparent")

			transparent.setup({
				extra_groups = { "NormalFloat", "FloatBorder", "FloatTitle", "TabLine", "TabLineFill", "TabLineSel" },
			})
			transparent.clear_prefix("BufferLine")
		end,
	},
}
