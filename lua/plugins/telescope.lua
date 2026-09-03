return {
	{
		"nvim-telescope/telescope.nvim",
		cmd = "Telescope",
		keys = {
			{ "<leader>gf", "<cmd>Telescope git_files<cr>", desc = "Git files" },
			{ "<leader>sf", "<cmd>Telescope find_files<cr>", desc = "Find files" },
			{ "<leader>sh", "<cmd>Telescope help_tags<cr>", desc = "Help tags" },
			{ "<leader>sg", "<cmd>Telescope live_grep<cr>", desc = "Live grep" },
			{ "<leader>sd", "<cmd>Telescope diagnostics<cr>", desc = "Diagnostics" },
			{ "<leader>sb", "<cmd>Telescope git_branches<cr>", desc = "Git branches" },
			{ "<leader>ss", "<cmd>Telescope colorscheme<cr>", desc = "Colorschemes" },
			{
				"<leader>sv",
				"<cmd>Telescope lsp_dynamic_workspace_symbols<cr>",
				desc = "Workspace symbols",
			},
			{
				"<leader>sc",
				function()
					require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") })
				end,
				desc = "Search Neovim config",
			},
			{
				"<leader>/",
				function()
					require("telescope.builtin").current_buffer_fuzzy_find(
						require("telescope.themes").get_dropdown({ previewer = false })
					)
				end,
				desc = "Search current buffer",
			},
		},
		dependencies = {
			{
				"nvim-telescope/telescope-fzf-native.nvim",
				build = "make",
			},
			"nvim-telescope/telescope-ui-select.nvim",
		},
		config = function()
			local telescope = require("telescope")
			local actions = require("telescope.actions")

			local function selection_window()
				for _, explorer in ipairs(Snacks.picker.get({ source = "explorer" })) do
					if explorer:is_focused() and vim.api.nvim_win_is_valid(explorer.main) then
						return explorer.main
					end
				end
				return 0
			end

			local function include_hidden()
				return { "--hidden", "--glob", "!**/.git/*" }
			end

			telescope.setup({
				defaults = {
					file_ignore_patterns = { "node_modules", ".git" },
					get_selection_window = selection_window,
					-- smart_case = true,
				},
				pickers = {
					find_files = {
						theme = "dropdown",
						previewer = false,
						hidden = true,
					},
					live_grep = {
						additional_args = include_hidden,
					},
					grep_string = {
						additional_args = include_hidden,
					},
					git_files = {
						theme = "dropdown",
						previewer = false,
					},
					buffers = {
						sort_mru = true,
						theme = "dropdown",
						previewer = false,
						mappings = {
							i = { ["<c-d>"] = actions.delete_buffer },
						},
					},
					man_pages = { sections = { "2", "3" } },
					lsp_references = { path_display = { "shorten" } },
					lsp_code_actions = { theme = "dropdown" },
					current_buffer_fuzzy_find = { theme = "dropdown" },
				},
				extensions = {
					fzf = {
						fuzzy = true,
						override_generic_sorter = true,
						override_file_sorter = true,
						case_mode = "smart_case",
					},
					["ui-select"] = {
						require("telescope.themes").get_dropdown({}),
					},
				},
			})

			telescope.load_extension("fzf")
			telescope.load_extension("ui-select")
		end,
	},
}
