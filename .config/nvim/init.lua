-- Neovim configuration to extend .vimrc
vim.cmd("source ~/.vimrc")

-- Native LSP insert-mode completion, Vim uses yegappan/lsp
vim.opt.completeopt:append({ "fuzzy", "menuone", "noselect", "popup" })
vim.opt.complete:append("o")
vim.o.autocomplete = true

local lsp_augroup = vim.api.nvim_create_augroup("my.lsp", {})

-- Show suggestions only after two characters: 'autocomplete' has no
-- minimum-chars option, so close the menu while the keyword prefix is shorter
-- than two characters; it reopens automatically on the next keystroke.
-- Uses CompleteChanged (not TextChangedI) because the menu opens asynchronously
-- after 'autocompletetimeout', i.e. after TextChangedI has already fired.
-- vim.api.nvim_create_autocmd("CompleteChanged", {
--   group = lsp_augroup,
--   callback = function(ev)
--     if vim.fn.pumvisible() == 0 then return end
--     local row, col = unpack(vim.api.nvim_win_get_cursor(0))
--     local prefix = vim.fn.matchstr(vim.api.nvim_buf_get_lines(ev.buf, row - 1, row, false)[1]:sub(1, col), "\\k\\+$")
--     if #prefix < 2 then vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-e>", true, false, true), "m", false) end
--   end,
-- })

vim.api.nvim_create_autocmd("LspAttach", {
  group = lsp_augroup,
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf, {})
    end
    -- local map = function(lhs, rhs)
    --   vim.keymap.set("n", lhs, rhs, { buffer = ev.buf })
    -- end
    -- map("gd", vim.lsp.buf.definition)
    -- map("K", vim.lsp.buf.hover)
    -- map("gr", vim.lsp.buf.references)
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
