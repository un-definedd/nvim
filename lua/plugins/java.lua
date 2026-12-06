return {
	{
		"mfussenegger/nvim-jdtls",
		ft = { "java" },
	},
	{
		"stevearc/overseer.nvim",
		cmd = {
			"OverseerRun",
			"OverseerToggle",
			"OverseerOpen",
			"OverseerClose",
			"OverseerShell",
			"OverseerTaskAction",
		},
		keys = {
			{ "<leader>or", "<cmd>OverseerRun<cr>", desc = "Run task" },
			{ "<leader>ot", "<cmd>OverseerToggle<cr>", desc = "Toggle task list" },
			{ "<leader>os", "<cmd>OverseerShell<cr>", desc = "Run shell task" },
			{
				"<leader>ol",
				function()
					local overseer = require("overseer")
					local tasks = overseer.list_tasks()
					if vim.tbl_isempty(tasks) then
						vim.notify("No previous Overseer tasks", vim.log.levels.INFO)
					else
						overseer.run_action(tasks[1], "restart")
					end
				end,
				desc = "Restart last task",
			},
		},
		opts = {},
	},
}
