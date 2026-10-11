return {
	{
		"akinsho/toggleterm.nvim", -- Open terminals inside nvim
		cmd = { "ToggleTerm", "TermExec" },
		keys = {
			{ "<C-t>", desc = "Toggle terminal" }, -- loads the plugin, then open_mapping takes over
		},
		opts = {
			open_mapping = [[<c-t>]],
			shading_factor = 2,
			direction = "float",
		},
	},
}
