return {
	{ "omacom/aether.nvim", branch = "v3" },
	{ "sainnhe/gruvbox-material" },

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
