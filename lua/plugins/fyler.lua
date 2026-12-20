return {
	{
		"FylerOrg/fyler.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		cmd = "Fyler",
		keys = {
			{
				"<leader>e",
				function()
					require("fyler").toggle()
				end,
				desc = "Toggle Fyler sidebar",
			},
		},
		opts = {
			kind = "split_right_most",
			use_as_default_explorer = false,
			integrations = { icon = "nvim_web_devicons" },
		},
	},
}
