return {
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = { "markdown" },
		cmd = { "RenderMarkdown" },
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		opts = {
			anti_conceal = { enabled = false },
		},
	},
}
