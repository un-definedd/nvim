return {
	{
		"lewis6991/gitsigns.nvim", -- Git indication
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			local keys = require("keshav.keymaps")
			local gs = require("gitsigns")
			local nav_options = {
				navigation_message = true,
				foldopen = false,
				wrap = false,
				greedy = false,
				count = 1,
				target = "all",
			}

			gs.setup({})

			keys.nmap("[g", function()
				gs.nav_hunk("next", nav_options)
			end)
			keys.nmap("]g", function()
				gs.nav_hunk("prev", nav_options)
			end)
			keys.lnmap("gb", gs.blame_line)
		end,
	},
}
