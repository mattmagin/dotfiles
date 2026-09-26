-- Options are automatically loaded before lazy.nvim startup.
require("config.remote_clipboard").setup()

vim.opt.relativenumber = false
-- Format on save, through the LazyVim conform.nvim formatter.
-- Toggle it for the session with <leader>uf, or for one buffer with <leader>uF.
vim.g.autoformat = true
