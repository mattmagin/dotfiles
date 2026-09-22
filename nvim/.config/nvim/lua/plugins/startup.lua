-- Start on a blank buffer with the file tree open, instead of the dashboard.
return {
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = { enabled = false },
    },
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    init = function()
      vim.api.nvim_create_autocmd("VimEnter", {
        group = vim.api.nvim_create_augroup("startup_neotree", { clear = true }),
        callback = function()
          -- only when nvim was opened bare: `nvim`, no file/dir args, no stdin
          if vim.fn.argc() > 0 or vim.g.startup_stdin then
            return
          end
          require("neo-tree.command").execute({ action = "show", position = "left" })
        end,
      })
      vim.api.nvim_create_autocmd("StdinReadPre", {
        callback = function()
          vim.g.startup_stdin = true
        end,
      })
    end,
  },
}
