return {
	{
		"MeanderingProgrammer/render-markdown.nvim",
		enabled = false,
		ft = { "markdown" },
		cmd = { "RenderMarkdown" },
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		opts = {
			anti_conceal = { enabled = false },
		},
	},
}
