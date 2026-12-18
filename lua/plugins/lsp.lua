-- name -> executable mason needs to install it (true: no requirement)
local servers = {
	bashls = "npm",
	clangd = "clangd",
	cssls = "npm",
	fish_lsp = "npm",
	gopls = "go",
	html = "npm",
	jsonls = "npm",
	lua_ls = true,
	ruff = true,
	rust_analyzer = true,
	svelte = "npm",
	tailwindcss = "npm",
	ts_ls = "npm",
	ty = "python3",
	yamlls = "npm",
}

if jit.os == "Windows" then
	servers.bashls = nil
	servers.powershell_es = true
end

local tools = {
	eslint_d = "npm",
	["java-debug-adapter"] = "java",
	["java-test"] = "java",
	jdtls = "java",
	prettierd = "npm",
	shellcheck = true,
	stylua = true,
	["vscode-spring-boot-tools"] = "java",
}

local function installable(requirements)
	local names = {}
	for name, executable in pairs(requirements) do
		if executable == true or vim.fn.executable(executable) == 1 then
			table.insert(names, name)
		end
	end
	table.sort(names)
	return names
end

return {
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		cmd = { "LspInfo", "LspStart", "LspStop", "LspRestart" },
		dependencies = {
			{
				"mason-org/mason.nvim",
				cmd = "Mason",
				opts = {
					ui = {
						border = "none",
						icons = {
							package_installed = "",
							package_pending = "",
							package_uninstalled = "✗",
						},
					},
				},
			},
			"mason-org/mason-lspconfig.nvim",
			{
				"folke/lazydev.nvim",
				ft = "lua",
				opts = {
					library = {
						{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
					},
				},
			},
			"WhoIsSethDaniel/mason-tool-installer.nvim",
			{
				"ray-x/lsp_signature.nvim",
				event = "LspAttach",
				opts = {},
			},
		},
		config = function()
			local enabled = installable(servers)

			require("mason-lspconfig").setup({
				ensure_installed = enabled,
				automatic_enable = false,
			})
			require("mason-tool-installer").setup({
				ensure_installed = installable(tools),
			})
			if vim.v.vim_did_enter == 1 then
				require("mason-tool-installer").run_on_start()
			end

			vim.lsp.config("*", {
				capabilities = require("cmp_nvim_lsp").default_capabilities(),
			})
			-- Per-project venv / mise interpreter for ty
			vim.lsp.config("ty", require("keshav.python_env").ty_config())
			vim.lsp.enable(enabled)
		end,
	},
}
