-- Show dotfiles in the tree and the pickers, without toggling for them.
return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      filesystem = {
        filtered_items = {
          hide_dotfiles = false, -- dotfiles render like any other file
          visible = false, -- leave the remaining filtered items hidden, not dimmed
          hide_gitignored = true,
        },
      },
    },
  },
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          files = { hidden = true },
          explorer = { hidden = true },
          grep = { hidden = true },
        },
      },
    },
  },
}
