local java_dap_initialized = {}

local function ensure_java_dap_configs()
	if vim.bo.filetype ~= "java" then
		return
	end
	local client = vim.lsp.get_clients({ bufnr = 0, name = "jdtls" })[1]
	if not client or java_dap_initialized[client.id] then
		return
	end
	java_dap_initialized[client.id] = true
	local ok, jdtls_dap = pcall(require, "jdtls.dap")
	if ok then
		pcall(jdtls_dap.setup_dap_main_class_configs)
	end
end

return {
	{
		"mfussenegger/nvim-jdtls",
		ft = { "java" },
	},
	{
		"JavaHello/spring-boot.nvim",
		ft = { "java", "yaml", "jproperties" },
		cmd = { "SpringBoot" },
		opts = function()
			return {
				java_cmd = require("keshav.java_env").server_java_bin(),
				jvm_args = { "-Xms128m", "-Xmx512m" },
				project_filter = function(root_dir)
					return require("spring_boot.util").has_spring_boot_dependency(root_dir)
				end,
			}
		end,
	},
	{
		"igorlfs/nvim-dap-view",
		version = "1.*",
		cmd = {
			"DapViewOpen",
			"DapViewClose",
			"DapViewToggle",
			"DapViewWatch",
			"DapViewHover",
			"DapViewJump",
			"DapViewShow",
			"DapViewNavigate",
		},
		keys = {
			{ "<leader>du", "<cmd>DapViewToggle<cr>", desc = "Toggle DAP view" },
			{ "<leader>dw", "<cmd>DapViewWatch<cr>", mode = { "n", "x" }, desc = "DAP watch expression" },
			{ "<leader>de", "<cmd>DapViewHover<cr>", mode = { "n", "x" }, desc = "DAP hover expression" },
		},
		opts = {
			auto_toggle = true,
			virtual_text = { enabled = true },
			help = { border = "rounded" },
			hover = { border = "rounded" },
		},
	},
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			"igorlfs/nvim-dap-view",
		},
		keys = {
			{
				"<leader>db",
				function()
					require("dap").toggle_breakpoint()
				end,
				desc = "DAP toggle breakpoint",
			},
			{
				"<leader>dB",
				function()
					require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
				end,
				desc = "DAP conditional breakpoint",
			},
			{
				"<leader>dc",
				function()
					ensure_java_dap_configs()
					require("dap").continue()
				end,
				desc = "DAP continue / start",
			},
			{
				"<leader>di",
				function()
					require("dap").step_into()
				end,
				desc = "DAP step into",
			},
			{
				"<leader>do",
				function()
					require("dap").step_over()
				end,
				desc = "DAP step over",
			},
			{
				"<leader>dO",
				function()
					require("dap").step_out()
				end,
				desc = "DAP step out",
			},
			{
				"<leader>dt",
				function()
					require("dap").terminate()
				end,
				desc = "DAP terminate",
			},
		},
		config = function()
			vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
			vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
			vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DiagnosticHint" })
			vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticWarn", linehl = "Visual" })
		end,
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
