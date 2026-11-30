-- Neovim configuration to extend .vimrc
vim.cmd("source ~/.vimrc")

local lsp_augroup = vim.api.nvim_create_augroup("my.lsp", {})

vim.api.nvim_create_autocmd("LspAttach", {
  group = lsp_augroup,
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf, {})
    end
  end,
})

-- Shortcut to reload ~/.config/nvim/init.lua
vim.keymap.set('n', '<Leader>r', '<cmd>luafile ~/.config/nvim/init.lua<CR>')

-- Turn off spell check in terminal
vim.api.nvim_create_autocmd({"TermOpen"}, {
  pattern = {"*"},
  command = "setlocal nospell",
})

-- No autocomplete menu while typing in the Telescope prompt ('autocomplete' is
-- global-local, so switch it off buffer-locally)
vim.api.nvim_create_autocmd("FileType", {
  pattern = "TelescopePrompt",
  group = vim.api.nvim_create_augroup("my.completion", {}),
  callback = function()
    vim.bo.autocomplete = false
  end,
})

-- Set test strategy to toggleterm
vim.g['test#strategy'] = "toggleterm"

require("bigfile").setup {
  filesize = 2,
  features = { -- features to disable
    "indent_blankline",
    "illuminate",
    "lsp",
    "treesitter",
    "syntax",
    "matchparen",
    "vimopts",
    "filetype",
	{
	  name = "gitgutter",
	  disable = function()
		vim.cmd "GitGutterBufferDisable"
	  end,
	}
  },
}

require("mason").setup()
require("mason-lspconfig").setup {
	ensure_installed = {
		"lua_ls",
		"vimls"
	}
}

require("toggleterm").setup{}

-- Telescope
vim.keymap.set('n', '<c-p>', '<cmd>Telescope find_files hidden=true<CR>')
vim.keymap.set('n', '<Leader>y', '<cmd>Telescope buffers<CR>')
vim.keymap.set('n', '<Leader>m', '<cmd>Telescope git_status<CR>')
vim.keymap.set('n', '<Leader>a', '<cmd>Telescope live_grep<CR>')

require('nvim-treesitter').install({ 'lua', 'python', 'typescript' })

vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'lua', 'python', 'javascript', 'typescript' },
  callback = function() vim.treesitter.start() end,
})
