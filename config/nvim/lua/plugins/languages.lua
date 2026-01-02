return {
	{ import = "lazyvim.plugins.extras.lang.ansible" },
	{
		"OXY2DEV/markview.nvim",
		lazy = false, -- Recommended
		priority = 49,
		-- ft = "markdown" -- If you decide to lazy-load anyway
	},
	{ -- VueJS
		"neovim/nvim-lspconfig",
		opts = {
			servers = {
				ansiblels = {
					cmd = { "ansible-language-server", "--stdio" },
					filetypes = { "yaml", "yaml.ansible" },
					settings = {
						ansible = {
							ansibleLint = {
								enabled = true,
							},
						},
					},
				},
			},
		},
		-- opts = function(_, opts)
		-- 	table.insert(opts.servers.vtsls.filetypes, "vue")
		-- 	LazyVim.extend(opts.servers.vtsls, "settings.vtsls.tsserver.globalPlugins", {
		-- 		{
		-- 			name = "@vue/typescript-plugin",
		-- 			location = "~/.nix-profile/lib/node_modules/@vue/language-server",
		-- 			languages = { "vue", "js" },
		-- 			configNamespace = "typescript",
		-- 			enableForWorkspaceTypeScriptVersions = true,
		-- 		},
		-- 	})
		-- end,
	},
	{
		"saghen/blink.cmp",
		opts = {
			completion = {
				list = {
					selection = { preselect = false, auto_insert = true },
				},
			},
		},
	},
}
