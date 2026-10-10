return {
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		opts = {
			dashboard = {
				enabled = true,
				preset = {
					header = "NVIM",
					keys = {
						{ key = "n", desc = "New file", action = ":ene | startinsert" },
						{ key = "f", desc = "Find file", action = ":lua Snacks.dashboard.pick('files')" },
						{ key = "g", desc = "Find text", action = ":lua Snacks.dashboard.pick('live_grep')" },
						{ key = "r", desc = "Recent files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
						{ key = "e", desc = "Explorer", action = ":Oil" },
						{ key = "q", desc = "Quit", action = ":qa" },
					},
				},
				sections = {
					{ section = "header" },
					{ section = "keys", gap = 1 },
				},
			},
			notifier = { enabled = false },
			picker = {
				enabled = true,
				hidden = true,
				ignored = true,
				actions = {
					force_quit = function()
						vim.cmd("qa!")
					end,
				},
				win = {
					input = {
						keys = {
							["<C-q>"] = { "force_quit", mode = { "n", "i" } },
						},
					},
					list = {
						keys = {
							["<C-q>"] = "force_quit",
						},
					},
				},
			},
		},
	},
}
