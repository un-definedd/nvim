local M = {}

function M.capabilities()
	local capabilities = vim.lsp.protocol.make_client_capabilities()
	capabilities.textDocument.completion.completionItem.snippetSupport = true

	local ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
	if ok then
		capabilities = cmp_nvim_lsp.default_capabilities(capabilities)
	end

	return capabilities
end

function M.on_attach(client, bufnr)
	if client.name == "ts_ls" or client.name == "lua_ls" then
		client.server_capabilities.documentFormattingProvider = false
	end

	local function map(keys, action, desc)
		vim.keymap.set("n", keys, action, { buffer = bufnr, desc = desc, silent = true })
	end

	map("<leader>r", vim.lsp.buf.rename, "LSP rename")
	map("<leader>ca", vim.lsp.buf.code_action, "LSP code action")
	map("gd", vim.lsp.buf.definition, "LSP definition")
	map("gD", vim.lsp.buf.declaration, "LSP declaration")
	map("gI", vim.lsp.buf.implementation, "LSP implementation")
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
	map("<leader>lf", function()
		vim.lsp.buf.format({ async = true })
	end, "Format with LSP")
	map("<leader>li", "<cmd>LspInfo<cr>", "LSP info")
	map("<leader>lq", vim.diagnostic.setloclist, "Diagnostics in location list")
	map("<leader>ls", vim.lsp.buf.signature_help, "LSP signature help")
	map("K", vim.lsp.buf.hover, "LSP hover")

	vim.api.nvim_buf_create_user_command(bufnr, "Format", function()
		vim.lsp.buf.format()
	end, { desc = "Format with LSP", force = true })
end

return M
