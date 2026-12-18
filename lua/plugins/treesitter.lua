local ensure_installed = {
	"comment",
	"fish",
	"gitcommit",
	"git_config",
	"gitignore",
	"groovy",
	"hyprlang",
	"java",
	"javascript",
	"json",
	"kotlin",
	"lua",
	"markdown",
	"markdown_inline",
	"properties",
	"python",
	"regex",
	"toml",
	"typescript",
	"vimdoc",
	"xml",
	"yaml",
}

-- Start highlighting and indentation for a buffer. Returns false if the parser isn't installed.
local function attach(buf, lang)
	if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then
		return false
	end
	if vim.treesitter.query.get(lang, "indents") then
		vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end
	return true
end

return {
	{
		"nvim-treesitter/nvim-treesitter", -- Syntax highlighting and much more
		branch = "main",
		build = ":TSUpdate",
		lazy = false,
		config = function()
			local ts = require("nvim-treesitter")
			ts.install(ensure_installed)

			local available = nil
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("keshav_treesitter", { clear = true }),
				callback = function(args)
					local lang = vim.treesitter.language.get_lang(args.match)
					if not lang or attach(args.buf, lang) then
						return
					end

					-- Install missing parsers on first use
					available = available or ts.get_available()
					if vim.list_contains(available, lang) then
						ts.install(lang):await(vim.schedule_wrap(function()
							attach(args.buf, lang)
						end))
					end
				end,
			})
		end,
	},
}
