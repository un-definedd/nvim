return {
	{
		"akinsho/bufferline.nvim",
		event = { "BufReadPost", "BufNewFile" },
		keys = {
			{ "<S-h>", "<cmd>BufferLineCyclePrev<cr>", desc = "Previous buffer" },
			{ "<S-l>", "<cmd>BufferLineCycleNext<cr>", desc = "Next buffer" },
			{ "<leader>bb", "<cmd>BufferLinePick<cr>", desc = "Pick buffer" },
			{ "<leader>bc", "<cmd>BufferLinePickClose<cr>", desc = "Pick buffer to close" },
			{ "<leader>bh", "<cmd>BufferLineCloseLeft<cr>", desc = "Close buffers to the left" },
			{ "<leader>bl", "<cmd>BufferLineCloseRight<cr>", desc = "Close buffers to the right" },
		},
		opts = {
			options = {
				show_buffer_icons = false,
				show_buffer_close_icons = false,
				indicator = {
					icon = "",
					style = "none",
				},
				separator_style = { "", "" },
			},
		},
	},
}
