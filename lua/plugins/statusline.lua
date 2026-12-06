local function lsp_clients()
	local names = {}
	for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
		table.insert(names, client.name)
	end
	table.sort(names)
	local label = table.concat(names, ",")
	if vim.b.java_jdk_major then
		local jdk = "jdk" .. tostring(vim.b.java_jdk_major)
		return label ~= "" and (label .. " " .. jdk) or jdk
	end
	return label
end

return {
	{
		"nvim-lualine/lualine.nvim",
		lazy = false,
		opts = {
			options = {
				theme = "auto_transparent",
				icons_enabled = false,
				component_separators = "",
				section_separators = "",
				globalstatus = true,
			},
			sections = {
				lualine_a = { "mode" },
				lualine_b = { "branch", "diagnostics" },
				lualine_c = {},
				lualine_x = { lsp_clients },
				lualine_y = { "filetype" },
				lualine_z = { "location", "progress" },
			},
		},
	},
	{
		"j-hui/fidget.nvim",
		version = "*",
		event = "LspAttach",
		opts = {},
	},
}
