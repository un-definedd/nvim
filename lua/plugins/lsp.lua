return {
	{
		"neovim/nvim-lspconfig",
		ft = {
			"bash",
			"c",
			"cpp",
			"css",
			"fish",
			"go",
			"html",
			"java",
			"javascript",
			"javascriptreact",
			"json",
			"lua",
			"powershell",
			"python",
			"rust",
			"svelte",
			"typescript",
			"typescriptreact",
			"yaml",
		},
		cmd = { "LspInfo", "LspStart", "LspStop", "LspRestart" },
		dependencies = {
			{ "mason-org/mason.nvim", cmd = "Mason", opts = {} },
			"mason-org/mason-lspconfig.nvim",
			{
				"folke/lazydev.nvim",
				ft = "lua",
				opts = {
					library = {
						{ path = "luvit-meta/library", words = { "vim%.uv" } },
						{ path = "/usr/share/awesome/lib/", words = { "awesome" } },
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
			local lsp = require("keshav.lsp")

			local function has_any_executable(executables)
				for _, exe in ipairs(executables) do
					if vim.fn.executable(exe) == 1 then
						return true
					end
				end
				return false
			end

			local function filter_by_executable(items, executable_map)
				local filtered = {}
				for _, name in ipairs(items) do
					local exes = executable_map[name]
					if not exes or has_any_executable(exes) then
						table.insert(filtered, name)
					end
				end
				return filtered
			end

			require("mason").setup({
				ui = {
					border = "none",
					icons = {
						package_installed = "",
						package_pending = "",
						package_uninstalled = "✗",
					},
				},
				log_level = vim.log.levels.INFO,
				max_concurrent_installers = 4,
			})

			local server_executables = {
				gopls = { "go" },
				clangd = { "clangd" },
				bashls = { "node", "npm" },
				cssls = { "node", "npm" },
				html = { "node", "npm" },
				jsonls = { "node", "npm" },
				pyright = { "node", "npm" },
				yamlls = { "node", "npm" },
				ts_ls = { "node", "npm" },
				svelte = { "node", "npm" },
				tailwindcss = { "node", "npm" },
				fish_lsp = { "npm" },
			}

			local servers = {
				"bashls",
				"clangd",
				"cssls",
				"gopls",
				"html",
				"jsonls",
				"lua_ls",
				"pyright",
				"rust_analyzer",
				"svelte",
				"tailwindcss",
				"ts_ls",
				"yamlls",
				"fish_lsp",
			}

			servers = filter_by_executable(servers, server_executables)

			if jit.os == "Windows" then
				table.insert(servers, "powershell_es")
				for index, server in ipairs(servers) do
					if server == "bashls" then
						table.remove(servers, index)
						break
					end
				end
			end

			require("mason-lspconfig").setup({
				ensure_installed = servers,
				automatic_enable = false,
			})

			for _, server in ipairs(servers) do
				vim.lsp.config(server, {
					on_attach = lsp.on_attach,
					capabilities = lsp.capabilities(),
				})
				vim.lsp.enable(server)
			end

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

			local tool_executables = {
				black = { "python", "python3" },
				isort = { "python", "python3" },
				pylint = { "python", "python3" },
				eslint_d = { "node", "npm" },
				prettierd = { "node", "npm" },
			}
			local tools = {
				"black",
				"eslint_d",
				"isort",
				"prettierd",
				"pylint",
				"shellcheck",
				"stylua",
			}

			require("mason-tool-installer").setup({
				ensure_installed = filter_by_executable(tools, tool_executables),
			})
		end,
	},
}
