-- Show dotfiles in the tree and the pickers, without toggling for them.
return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      -- Match the <C-n> new-file key from lua/config/vscode_keys.lua. In the
      -- tree the new file lands next to the node under the cursor, which is
      -- what the same key does in VSCode's explorer.
      window = {
        mappings = {
          ["<C-n>"] = "add",
        },
      },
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
