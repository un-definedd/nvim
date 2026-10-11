return {
	"stevearc/conform.nvim",
	event = "BufWritePre",
	cmd = "ConformInfo",
	keys = {
		{
			"<leader>mp",
			function()
				require("conform").format()
			end,
			mode = { "n", "v" },
			desc = "Format file or range (in visual mode)",
		},
	},
	init = function()
		vim.api.nvim_create_user_command("Format", function(args)
			local range = nil
			if args.count ~= -1 then
				local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
				range = { start = { args.line1, 0 }, ["end"] = { args.line2, end_line:len() } }
			end
			require("conform").format({ range = range })
		end, { range = true, desc = "Format buffer or range with conform" })
	end,
	opts = {
		formatters_by_ft = {
			javascript = { "prettierd" },
			typescript = { "prettierd" },
			javascriptreact = { "prettierd" },
			typescriptreact = { "prettierd" },
			svelte = { "prettierd" },
			css = { "prettierd" },
			html = { "prettierd" },
			json = { "prettierd" },
			yaml = { "prettierd" },
			markdown = { "prettierd" },
			graphql = { "prettierd" },
			liquid = { "prettierd" },
			lua = { "stylua" },
			python = { "ruff_format" },
		},
		default_format_opts = {
			lsp_format = "fallback",
			timeout_ms = 1000,
		},
		format_on_save = true,
	},
}
