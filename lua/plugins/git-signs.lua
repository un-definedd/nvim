local function nav_hunk(direction)
	return function()
		require("gitsigns").nav_hunk(direction, {
			navigation_message = true,
			foldopen = false,
			wrap = false,
			greedy = false,
			target = "all",
		})
	end
end

return {
	{
		"lewis6991/gitsigns.nvim", -- Git indication
		event = { "BufReadPre", "BufNewFile" },
		keys = {
			{ "[g", nav_hunk("next"), desc = "Next git hunk" },
			{ "]g", nav_hunk("prev"), desc = "Previous git hunk" },
			{
				"<leader>gb",
				function()
					require("gitsigns").blame_line()
				end,
				desc = "Git blame line",
			},
		},
		opts = {},
	},
}
