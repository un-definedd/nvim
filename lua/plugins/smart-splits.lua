local function smart_split(action)
	return function()
		require("smart-splits")[action]()
	end
end

return {
	{
		"mrjones2014/smart-splits.nvim", -- Navigate between Neovim and terminal panes
		lazy = false,
		keys = {
			{ "<C-h>", smart_split("move_cursor_left"), desc = "Move to left split" },
			{ "<C-j>", smart_split("move_cursor_down"), desc = "Move to lower split" },
			{ "<C-k>", smart_split("move_cursor_up"), desc = "Move to upper split" },
			{ "<C-l>", smart_split("move_cursor_right"), desc = "Move to right split" },
			{ "<S-Left>", smart_split("resize_left"), desc = "Resize split left" },
			{ "<S-Down>", smart_split("resize_down"), desc = "Resize split down" },
			{ "<S-Up>", smart_split("resize_up"), desc = "Resize split up" },
			{ "<S-Right>", smart_split("resize_right"), desc = "Resize split right" },
		},
		config = function()
			require("smart-splits").setup({})
		end,
	},
}
