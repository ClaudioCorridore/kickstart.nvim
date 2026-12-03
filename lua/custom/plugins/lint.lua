-- Linting for filetypes without a language server. Kept here, rather than enabling
-- kickstart.plugins.lint, to avoid its markdownlint default and upstream conflicts.
vim.pack.add { 'https://github.com/mfussenegger/nvim-lint' }

local lint = require 'lint'
lint.linters_by_ft = {
  make = { 'checkmake' },
}

vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = vim.api.nvim_create_augroup('custom-lint', { clear = true }),
  callback = function(args)
    if vim.bo[args.buf].modifiable then lint.try_lint() end
  end,
})
