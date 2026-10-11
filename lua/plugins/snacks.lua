local function pick(source, opts)
	return function()
		Snacks.picker.pick(source, opts)
	end
end

return {
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		keys = {
			{ "<leader>sf", pick("files"), desc = "Find files" },
			{ "<leader>gf", pick("git_files"), desc = "Git files" },
			{ "<leader>sh", pick("help"), desc = "Help tags" },
			{ "<leader>sg", pick("grep"), desc = "Live grep" },
			{ "<leader>sd", pick("diagnostics"), desc = "Diagnostics" },
			{ "<leader>sb", pick("git_branches"), desc = "Git branches" },
			{ "<leader>ss", pick("colorschemes"), desc = "Colorschemes" },
			{ "<leader>sv", pick("lsp_workspace_symbols"), desc = "Workspace symbols" },
			{ "<leader>sc", pick("files", { cwd = vim.fn.stdpath("config") }), desc = "Search Neovim config" },
			{ "<leader>/", pick("lines"), desc = "Search current buffer" },
			{ "<leader>bf", pick("buffers"), desc = "Buffers" },
			{
				"<leader>q",
				function()
					Snacks.bufdelete()
				end,
				desc = "Close current buffer",
			},
			{
				"<leader>gg",
				function()
					Snacks.lazygit()
				end,
				desc = "Lazygit",
			},
			{
				"<leader>z",
				function()
					Snacks.zen()
				end,
				desc = "Zen mode",
			},
		},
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
				sources = {
					files = { hidden = true, layout = { preset = "select" } },
					git_files = { layout = { preset = "select" } },
					grep = { hidden = true },
					buffers = {
						layout = { preset = "select" },
						win = {
							input = {
								keys = {
									["<c-d>"] = { "bufdelete", mode = { "n", "i" } },
								},
							},
						},
					},
				},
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
