return {
	{
		"mason-org/mason-lspconfig.nvim",
		opts = {},
		dependencies = {
			{ "mason-org/mason.nvim", opts = {} },
			"neovim/nvim-lspconfig",
			"WhoIsSethDaniel/mason-tool-installer.nvim",
			{
				"ray-x/lsp_signature.nvim", -- Show function signature when you type
				event = "VeryLazy",
				config = function(_, opts)
					require("lsp_signature").setup(opts)
				end,
			},
		},
		config = function()
			local lspconfig = require("lspconfig")
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			capabilities.textDocument.completion.completionItem.snippetSupport = true
			capabilities = require("cmp_nvim_lsp").default_capabilities(capabilities)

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

			-- mason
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
				-- Go
				gopls = { "go" },
				-- C/C++
				clangd = { "clangd" },
				-- Node-based language servers
				bashls = { "node", "npm" },
				cssls = { "node", "npm" },
				html = { "node", "npm" },
				jsonls = { "node", "npm" },
				pyright = { "node", "npm" },
				yamlls = { "node", "npm" },
				ts_ls = { "node", "npm" },
				svelte = { "node", "npm" },
				tailwindcss = { "node", "npm" },
				-- Fish language server (requires npm in practice)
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

			local is_win = jit.os == "Windows"
			if is_win then
				table.insert(servers, "powershell_es")
				table.remove(servers, 1) -- remove bash lsp in windows
			end

			require("mason-lspconfig").setup({
				ensure_installed = servers,
				automatic_enable = false,
			})

			local on_attach = function(client, bufnr)
				if client.name == "ts_ls" then
					client.server_capabilities.documentFormattingProvider = false
				end

				if client.name == "sumneko_lua" then
					client.server_capabilities.documentFormattingProvider = false
				end

				local bufmap = function(keys, func)
					vim.keymap.set("n", keys, func, { buffer = bufnr, silent = true })
				end

				local builtins = require("telescope.builtin")

				bufmap("<leader>r", vim.lsp.buf.rename)
				bufmap("<leader>ca", vim.lsp.buf.code_action)

				bufmap("gd", vim.lsp.buf.definition)
				bufmap("gD", vim.lsp.buf.declaration)
				bufmap("gI", vim.lsp.buf.implementation)
				bufmap("<leader>D", vim.lsp.buf.type_definition)
				bufmap("gr", builtins.lsp_references)
				bufmap("<leader>lr", vim.lsp.buf.references)
				bufmap("<leader>ld", vim.diagnostic.open_float)
				bufmap("<leader>lf", function()
					vim.lsp.buf.format({ async = true })
				end)
				bufmap("<leader>li", "<cmd>LspInfo<cr>")
				bufmap("<leader>lq", vim.diagnostic.setloclist)
				bufmap("<leader>ls", vim.lsp.buf.signature_help)

				bufmap("K", vim.lsp.buf.hover)

				vim.api.nvim_buf_create_user_command(bufnr, "Format", function(_)
					vim.lsp.buf.format()
				end, {})
			end

			for _, server in ipairs(servers) do
				if server ~= "lua_ls" and server ~= "fish_lsp" then
					lspconfig[server].setup({
						on_attach = on_attach,
						capabilities = capabilities,
					})
				end
			end

			lspconfig.lua_ls.setup({
				on_attach = on_attach,
				capabilities = capabilities,
				settings = {
					Lua = {
						telemetry = { enable = false },
						format = {
							enable = false,
						},
						diagnostics = {
							globals = { "vim" },
						},
						workspace = {
							checkThirdParty = false,
							library = {
								[vim.fn.expand("$VIMRUNTIME/lua")] = true,
								[vim.fn.stdpath("config") .. "/lua"] = true,
							},
						},
					},
				},
			})

			lspconfig.fish_lsp.setup({
				cmd = { "fish-lsp", "start" },
				on_attach = on_attach,
				capabilities = capabilities,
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

			local tool_executables = {
				-- Python-based tools
				black = { "python", "python3" },
				isort = { "python", "python3" },
				pylint = { "python", "python3" },
				-- Node-based tools
				eslint_d = { "node", "npm" },
				prettierd = { "node", "npm" },
			}

			local mason_tool_installer = require("mason-tool-installer")
			local tools = {
				"black",
				"eslint_d",
				"isort",
				"prettierd",
				"pylint",
				"shellcheck",
				"stylua",
			}
			tools = filter_by_executable(tools, tool_executables)
			mason_tool_installer.setup({
				ensure_installed = tools,
			})
		end,
	},
}
