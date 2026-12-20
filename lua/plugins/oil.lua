return {
	{
		"stevearc/oil.nvim",
		lazy = false, -- needed to replace netrw when opening directories
		keys = {
			{ "<leader>E", "<cmd>Oil<cr>", desc = "File explorer" },
			{ "<leader>e", "<cmd>Oil --float<cr>", desc = "Open Oil in a popup" },
		},
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			local function set_float_highlights()
				vim.api.nvim_set_hl(0, "OilFloatBorder", { fg = "#8aafaa" })
				vim.api.nvim_set_hl(0, "OilFloatTitle", { fg = "#8aafaa", bold = true })
			end
			set_float_highlights()
			vim.api.nvim_create_autocmd("ColorScheme", { callback = set_float_highlights })

			require("oil").setup({
				columns = { "icon" },
				float = {
					border = "rounded",
					max_width = 0.75,
					max_height = 0.75,
					get_win_title = function(win)
						local buf = vim.api.nvim_win_get_buf(win)
						local path = require("oil").get_current_dir(buf) or vim.api.nvim_buf_get_name(buf)
						return "  " .. vim.fn.fnamemodify(path, ":~") .. "  "
					end,
					win_options = {
						number = false,
						relativenumber = false,
						signcolumn = "no",
						statuscolumn = "  ",
						winhighlight = "FloatBorder:OilFloatBorder,FloatTitle:OilFloatTitle",
					},
				},
				keymaps = {
					["<C-h>"] = false,
					["<C-l>"] = false,
					["<C-k>"] = false,
					["<C-j>"] = false,
					-- ["<M-h>"] = "actions.select_split",
				},
				view_options = {
					show_hidden = true,
				},
			})

			-- Neovim can reuse the popup's window options for the same directory.
			vim.api.nvim_create_autocmd("BufWinEnter", {
				pattern = "oil://*",
				callback = function()
					if vim.api.nvim_win_get_config(0).relative == "" and vim.wo.winhighlight:find("OilFloatBorder") then
						vim.cmd("setlocal number< relativenumber< statuscolumn< winhighlight<")
					end
				end,
			})
		end,
	},
}
