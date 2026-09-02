local function dap(action)
	return function()
		require("dap")[action]()
	end
end

return {
	{
		"mfussenegger/nvim-dap",
		keys = {
			{ "<leader>dc", dap("continue"), desc = "DAP continue" },
			{ "<leader>db", dap("toggle_breakpoint"), desc = "DAP toggle breakpoint" },
			{ "<leader>dn", dap("step_over"), desc = "DAP step over" },
			{ "<leader>di", dap("step_into"), desc = "DAP step into" },
			{ "<leader>do", dap("step_out"), desc = "DAP step out" },
			{
				"<leader>dr",
				function()
					require("dap").repl.open()
				end,
				desc = "DAP REPL",
			},
			{ "<leader>dt", dap("terminate"), desc = "DAP terminate" },
		},
	},
}
