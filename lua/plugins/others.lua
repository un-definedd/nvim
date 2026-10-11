return {
	{ "ThePrimeagen/vim-be-good", cmd = "VimBeGood" },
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

	-- Sync-edit html/jsx tags
	{
		"windwp/nvim-ts-autotag",
		event = { "BufReadPost", "BufNewFile" },
		opts = {},
	},

	-- Play with delimiters
	{ "kylechui/nvim-surround", event = "VeryLazy", opts = {} },

	-- Make native gc comments use the right style in jsx/tsx, vue, etc.
	{
		"JoosepAlviste/nvim-ts-context-commentstring",
		event = { "BufReadPost", "BufNewFile" },
		config = function()
			require("ts_context_commentstring").setup({ enable_autocmd = false })

			local get_option = vim.filetype.get_option
			---@diagnostic disable-next-line: duplicate-set-field
			vim.filetype.get_option = function(filetype, option)
				return option == "commentstring"
						and require("ts_context_commentstring.internal").calculate_commentstring()
					or get_option(filetype, option)
			end
		end,
	},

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
