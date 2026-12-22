local Ms = {
	-- Pairs and tags
	-- {
	--     'windwp/nvim-autopairs',
	--     event = "InsertEnter",
	--     opts = {} -- this is equalent to setup({}) function
	-- },
	[1] = "windwp/nvim-ts-autotag",
	ft = { "html", "xml", "javascriptreact", "typescriptreact", "vue", "svelte", "astro" },
	opts = {},
}

return Ms
