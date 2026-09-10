local function work_jdk_21()
	local win_user = vim.env.NVIM_WIN_USER
	if not win_user or win_user == "" then
		return nil
	end

	local path = vim.env.NVIM_JDK_21
	if not path or path == "" then
		path = ("C:/Users/%s/tools/java/jdk-21"):format(win_user)
	end

	local uv = vim.uv or vim.loop
	return uv.fs_stat(path) and path or nil
end

local function java_mappings(bufnr)
	local function map(lhs, rhs, desc)
		vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc, silent = true })
	end

	map("<leader>jo", function()
		vim.lsp.buf.code_action({
			apply = true,
			context = { only = { "source.organizeImports" } },
		})
	end, "Java organize imports")
	map("<leader>jr", "<cmd>JavaRunnerRunMain<cr>", "Java run main")
	map("<leader>js", "<cmd>JavaRunnerStopMain<cr>", "Java stop main")
	map("<leader>jl", "<cmd>JavaRunnerToggleLogs<cr>", "Java runner logs")
	map("<leader>jt", "<cmd>JavaTestRunCurrentMethod<cr>", "Java test method")
	map("<leader>jT", "<cmd>JavaTestRunCurrentClass<cr>", "Java test class")
	map("<leader>jp", "<cmd>JavaProfile<cr>", "Java profile")
	map("<leader>jR", "<cmd>JavaSettingsChangeRuntime<cr>", "Java change runtime")
end

return {
	{
		"JavaHello/spring-boot.nvim",
		enabled = false,
	},
	{
		"nvim-java/nvim-java",
		enabled = false,
		ft = "java",
		dependencies = {
			"MunifTanjim/nui.nvim",
			"mfussenegger/nvim-dap",
		},
		config = function()
			local jdk_21 = work_jdk_21()
			local java_opts = {
				jdtls = { auto_install = true },
				lombok = { enable = true, auto_install = true },
				java_debug_adapter = { enable = true, auto_install = true },
				java_test = { enable = true, auto_install = true },
				spring_boot_tools = { enable = false },
				log = {
					use_console = false,
					use_file = true,
					level = "warn",
					log_file = vim.fn.stdpath("state") .. "/nvim-java.log",
					max_lines = 1000,
					show_location = false,
				},
			}

			if jdk_21 then
				java_opts.jdk = {
					auto_install = false,
					path = jdk_21,
				}
			end

			require("java").setup(java_opts)

			local lsp = require("keshav.lsp")
			vim.lsp.config("jdtls", {
				capabilities = lsp.capabilities(),
				on_attach = function(client, bufnr)
					lsp.on_attach(client, bufnr)
					java_mappings(bufnr)
				end,
				settings = {
					java = {
						configuration = {
							updateBuildConfiguration = "interactive",
						},
						eclipse = { downloadSources = true },
						maven = { downloadSources = true },
						signatureHelp = { enabled = true },
						sources = {
							organizeImports = {
								starThreshold = 9999,
								staticStarThreshold = 9999,
							},
						},
					},
				},
			})
			vim.lsp.enable("jdtls")
		end,
	},
}
