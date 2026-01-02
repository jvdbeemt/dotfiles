-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
-- Add any additional autocmds here

local function augroup(name)
	return vim.api.nvim_create_augroup("dons_" .. name, { clear = true })
end

-- Autowrap for md files
vim.api.nvim_create_autocmd({ "FileType" }, {
	group = augroup("markdown"),
	pattern = { "markdown" },
	callback = function()
		-- vim.opt.formatoptions:append("a")
		vim.opt_local.spelllang = "nl"
	end,
})
