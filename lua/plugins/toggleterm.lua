local lazygit

return {
	{
		"akinsho/toggleterm.nvim", -- Open terminals inside nvim
		cmd = { "ToggleTerm", "TermExec" },
		keys = {
			{ "<C-t>", "<cmd>ToggleTerm<cr>", desc = "Toggle terminal" },
			{
				"<leader>gg",
				function()
					lazygit:toggle()
				end,
				desc = "Lazygit",
			},
		},
		config = function()
			local toggleterm = require("toggleterm")

			toggleterm.setup({
				open_mapping = [[<c-t>]],
				hide_numbers = true,
				shade_filetypes = {},
				shade_terminals = true,
				shading_factor = 2,
				start_in_insert = true,
				insert_mappings = true,
				persist_size = true,
				direction = "float",
				close_on_exit = true,
				shell = vim.o.shell,
			})

			local Terminal = require("toggleterm.terminal").Terminal
			lazygit = Terminal:new({
				cmd = "lazygit",
				hidden = true,
				float_opts = {
					width = vim.api.nvim_win_get_width(0),
					height = vim.api.nvim_win_get_height(0),
					border = "none",
					winblend = 0,
				},
			})
		end,
	},
}
