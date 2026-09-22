-- Show dotfiles in the tree, without toggling for them.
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
}
