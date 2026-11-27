-- Лидер
vim.g.mapleader = " "

-- Горячая клавиша вставки (inoremap jk <esc>)
vim.api.nvim_set_keymap("i", "jk", "<Esc>", { noremap = true, silent = true })

-- NeoTree
vim.keymap.set('n', '<leader>e', ':Neotree<CR>')
vim.keymap.set('n', '<leader>o', ':Neotree close<CR>')

vim.keymap.set("n", "<leader>r", vim.lsp.buf.rename)

-- telescope
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, {})
vim.keymap.set('n', '<leader>fw', builtin.live_grep, {})
vim.keymap.set('n', '<leader>fb', builtin.buffers, {})
vim.keymap.set('n', '<leader>fh', builtin.help_tags, {})
vim.keymap.set('n', '<leader>gb', builtin.git_branches, {})
vim.keymap.set('n', '<leader>gc', builtin.git_commits, {})
vim.keymap.set('n', '<leader>gs', builtin.git_status, {})
vim.keymap.set('n', '<leader>ls', builtin.lsp_document_symbols, {})
vim.keymap.set('n', 'gr', builtin.lsp_references,
{noremap = true, silent = true})
vim.keymap.set('n', 'gd', builtin.lsp_definitions,
{noremap = true, silent = true})
vim.keymap.set('n', 'gi', builtin.lsp_implementations,
{noremap = true, silent = true})


vim.keymap.set('n', '<leader>bn', ':bn<CR>')
vim.keymap.set('n', '<leader>bp', ':bp<CR>')
vim.keymap.set('n', '<leader>bd', ':bd<CR>')
vim.keymap.set('n', '<leader>bt', ':b#<CR>')


-- mapping show errors
vim.keymap.set('n', '<leader>se', vim.diagnostic.open_float)

-- Глобальные маппинги для LSP
vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, { desc = 'Code Action' })
vim.keymap.set('n', '<leader>cf', function() require('config.format').format() end, { desc = 'Format document' })
vim.keymap.set('n', '<leader>ci', function()
    require('config.format').organize_imports(vim.api.nvim_get_current_buf())
end, { desc = 'Organize imports' })
