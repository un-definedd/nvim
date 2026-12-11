-- Drop Neovim's default gr* LSP maps so `gr` (references) fires without waiting
for _, lhs in ipairs({ "grn", "grr", "gra", "gri", "grt", "grx" }) do
	pcall(vim.keymap.del, { "n", "x" }, lhs)
end

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("keshav_lsp", { clear = true }),
	callback = function(args)
		local function map(keys, action, desc)
			vim.keymap.set("n", keys, action, { buffer = args.buf, desc = desc, silent = true })
		end

		map("<leader>r", vim.lsp.buf.rename, "LSP rename")
		map("<leader>ca", vim.lsp.buf.code_action, "LSP code action")
		map("gd", vim.lsp.buf.definition, "LSP definition")
		map("gD", vim.lsp.buf.declaration, "LSP declaration")
		map("gi", vim.lsp.buf.implementation, "LSP implementation")
		map("<leader>D", vim.lsp.buf.type_definition, "LSP type definition")
		map("gr", function()
			Snacks.picker.lsp_references()
		end, "LSP references")
		map("<leader>lr", function()
			vim.lsp.buf.references(nil, { loclist = true })
		end, "LSP references in location list")
		map("<leader>ld", function()
			vim.diagnostic.open_float({ scope = "line" })
		end, "Line diagnostics")
		map("<leader>li", "<cmd>checkhealth vim.lsp<cr>", "LSP info")
		map("<leader>lq", vim.diagnostic.setloclist, "Diagnostics in location list")
		map("<leader>ls", vim.lsp.buf.signature_help, "LSP signature help")
	end,
})

vim.diagnostic.config({
	virtual_text = true,
	signs = {
		text = {
			[vim.diagnostic.severity.HINT] = "",
			[vim.diagnostic.severity.ERROR] = "",
			[vim.diagnostic.severity.INFO] = "",
			[vim.diagnostic.severity.WARN] = "",
		},
	},
	update_in_insert = true,
	underline = true,
	severity_sort = true,
	float = {
		focusable = true,
		style = "minimal",
		border = "rounded",
		source = "if_many",
		header = "",
		prefix = "",
	},
})
