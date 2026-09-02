local function work_jdk(version)
	local win_user = vim.env.NVIM_WIN_USER
	if not win_user or win_user == "" then
		return nil
	end

	return ("C:/Users/%s/tools/java/jdk-%s"):format(win_user, version)
end

local jdk_11 = vim.env.NVIM_JDK_11 or work_jdk("11")
local jdk_21 = vim.env.NVIM_JDK_21 or work_jdk("21")

local function existing_path(path)
	local uv = vim.uv or vim.loop
	return path and path ~= "" and uv.fs_stat(path) and path or nil
end

jdk_11 = existing_path(jdk_11)
jdk_21 = existing_path(jdk_21)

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
		ft = "java",
		dependencies = {
			"MunifTanjim/nui.nvim",
			"mfussenegger/nvim-dap",
		},
		config = function()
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

			java_opts.jdk = {
				auto_install = false,
				path = jdk_21,
			}

			local previous_java_home = vim.env.JAVA_HOME
			if jdk_21 then
				vim.env.JAVA_HOME = jdk_21
			end

			local ok, setup_error = xpcall(function()
				require("java").setup(java_opts)
			end, debug.traceback)

			if jdk_21 then
				vim.env.JAVA_HOME = previous_java_home
			end
			if not ok then
				error(setup_error)
			end

			local runtimes = {}
			if jdk_11 then
				table.insert(runtimes, { name = "JavaSE-11", path = jdk_11, default = true })
			end
			if jdk_21 then
				table.insert(runtimes, { name = "JavaSE-21", path = jdk_21, default = not jdk_11 })
			end

			local java_settings = {
				updateBuildConfiguration = "interactive",
			}
			if #runtimes > 0 then
				java_settings.runtimes = runtimes
			end

			local lsp = require("keshav.lsp")
			vim.lsp.config("jdtls", {
				capabilities = lsp.capabilities(),
				on_attach = function(client, bufnr)
					lsp.on_attach(client, bufnr)
					java_mappings(bufnr)
				end,
				settings = {
					java = {
						configuration = java_settings,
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
