return {
	{
		"sainnhe/gruvbox-material",
		lazy = false,
		priority = 1000,
	},

	{
		"NvChad/nvim-colorizer.lua",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			filetypes = {
				"conf",
				"css",
				"html",
				"javascript",
				"javascriptreact",
				"json",
				"jsonc",
				"lua",
				"typescript",
				"typescriptreact",
				"yaml",
				"toml",
			},
			user_default_options = {
				RGB = true,
				RRGGBB = true,
				names = false,
				RRGGBBAA = false,
				AARRGGBB = true,
				rgb_fn = false,
				hsl_fn = false,
				css = false,
				css_fn = false,
				tailwind = true,
				mode = "background",
			},
		},
	},
}
