return {
	{
		"stevearc/oil.nvim",
		lazy = false, -- needed to replace netrw when opening directories
		keys = {
			{ "<leader>E", "<cmd>Oil<cr>", desc = "Open Oil" },
		},
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("oil").setup({
				columns = { "icon" },
				keymaps = {
					["<C-h>"] = false,
					["<C-l>"] = false,
					["<C-k>"] = false,
					["<C-j>"] = false,
					-- ["<M-h>"] = "actions.select_split",
				},
				view_options = {
					show_hidden = true,
				},
			})
		end,
	},
}
