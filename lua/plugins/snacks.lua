local function focus_editor(picker)
	if vim.api.nvim_win_is_valid(picker.main) then
		vim.api.nvim_set_current_win(picker.main)
	end
end

local function explorer_confirm(picker, item, action)
	require("snacks.explorer.actions").actions.confirm(picker, item, action)

	if item and not item.dir and not picker.input.filter.meta.searching then
		vim.schedule(function()
			focus_editor(picker)
		end)
	end
end

return {
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		keys = {
			{
				"<leader>e",
				function()
					Snacks.explorer()
				end,
				desc = "File explorer",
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
						{ key = "e", desc = "Explorer", action = ":lua Snacks.explorer()" },
						{ key = "q", desc = "Quit", action = ":qa" },
					},
				},
				sections = {
					{ section = "header" },
					{ section = "keys", gap = 1 },
				},
			},
			explorer = {
				enabled = true,
				replace_netrw = true,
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
					explorer_confirm = explorer_confirm,
					focus_editor = focus_editor,
				},
				sources = {
					explorer = {
						layout = { layout = { position = "right" } },
						win = {
							list = {
								keys = {
									["<CR>"] = "explorer_confirm",
									["<2-LeftMouse>"] = "explorer_confirm",
									["l"] = "explorer_confirm",
									["<C-h>"] = "focus_editor",
								},
							},
						},
					},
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
