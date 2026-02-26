return {
	{
		"nvim-treesitter/nvim-treesitter", -- Syntax highlighting and much more
		build = ":TSUpdate",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			require("nvim-treesitter.configs").setup({
				auto_install = true,
				highlight = { enable = true },
				sync_install = false,
				autopairs = {
					enable = true,
				},
				-- Skip managing the Lua parser; modern Neovim ships it built-in,
				-- and older nvim-treesitter versions can fail updating it.
				ignore_install = { "lua" },
				modules = {},
				indent = { enable = true },
				ensure_installed = {
					"comment",
					"gitcommit",
					"git_config",
					"gitignore",
					"java",
					"javascript",
					"json",
					"jsonc",
					"hyprlang",
					"lua",
					"markdown",
					"markdown_inline",
					"toml",
					"typescript",
					"vimdoc",
					"yaml",
					"fish",
				},
			})
		end,
	},
}
