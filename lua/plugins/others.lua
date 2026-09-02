return {
	{ "ThePrimeagen/vim-be-good", cmd = "VimBeGood" },
	{ "folke/zen-mode.nvim", cmd = "ZenMode" },
	{
		"mg979/vim-visual-multi",
		event = { "BufReadPost", "BufNewFile" },
		init = function()
			vim.g.VM_maps = { ["I BS"] = "" }
		end,
	},
	"nvim-lua/plenary.nvim", -- dependency for many plugins
	{ "tpope/vim-repeat", event = { "BufReadPost", "BufNewFile" } },
	{ "tpope/vim-sleuth", event = { "BufReadPost", "BufNewFile" } },
	{ "wellle/targets.vim", event = { "BufReadPost", "BufNewFile" } },
	{
		"famiu/bufdelete.nvim",
		cmd = { "Bdelete", "Bwipeout" },
		keys = {
			{ "<leader>q", "<cmd>Bdelete<cr>", desc = "Close current buffer" },
		},
	},

	-- Sync-edit html/jsx tags
	{
		"windwp/nvim-ts-autotag",
		event = { "BufReadPost", "BufNewFile" },
		opts = {},
	},

	-- Comment stuff in jsx/tsx correctly
	{ "JoosepAlviste/nvim-ts-context-commentstring", event = "BufRead" },

	-- Play with delimiters
	{ "kylechui/nvim-surround", event = "VeryLazy", opts = {} },

	-- Dashboard
	{ "mhinz/vim-startify", cmd = "Startify" },

	-- Smart comments
	{ "numToStr/Comment.nvim", event = { "BufReadPost", "BufNewFile" }, opts = {} },

	-- Better inc/dec using C-a and C-x
	{
		"nat-418/boole.nvim",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			mappings = {
				increment = "<C-a>",
				decrement = "<C-x>",
			},
		},
	},

	-- View nicer diagnostics
	{
		"folke/trouble.nvim",
		cmd = { "Trouble", "TroubleToggle" },
		keys = {
			{ "<leader>od", "<cmd>Trouble diagnostics<cr>", desc = "Open diagnostics" },
			{ "<leader>st", "<cmd>Trouble<cr>", desc = "Trouble menu" },
		},
		opts = {
			height = 5,
			padding = false,
		},
	},

	-- Highlight todos and other markers
	{
		"folke/todo-comments.nvim",
		event = { "BufReadPost", "BufNewFile" },
		opts = {
			colors = {
				error = { "DiagnosticError", "ErrorMsg", "#EA6962" },
				warning = { "DiagnosticWarn", "WarningMsg", "#D8A657" },
				info = { "DiagnosticInfo", "#7DAEA3" },
				hint = { "DiagnosticHint", "#89B482" },
				default = { "Identifier", "#D3869B" },
				test = { "Identifier", "#E78A4E" },
			},
		},
	},
}
