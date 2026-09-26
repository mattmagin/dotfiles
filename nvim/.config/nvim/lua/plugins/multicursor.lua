-- VSCode-style multiple cursors.
-- Keys follow VSCode where a terminal can send the combination; each mapping
-- notes the VSCode original when it differs.
return {
  {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    keys = {
      { "<C-d>", mode = { "n", "x" }, desc = "Add cursor at next match" },
      { "<C-S-d>", mode = { "n", "x" }, desc = "Skip to next match" },
      { "<C-S-l>", mode = { "n", "x" }, desc = "Add cursor at every match" },
      { "<C-A-Up>", mode = { "n", "x" }, desc = "Add cursor above" },
      { "<C-A-Down>", mode = { "n", "x" }, desc = "Add cursor below" },
      { "<C-LeftMouse>", mode = "n", desc = "Add cursor at click" },
      { "<M-LeftMouse>", mode = "n", desc = "Add cursor at click" },
      { "<C-q>", mode = { "n", "x" }, desc = "Toggle cursors" },
    },
    config = function()
      local mc = require("multicursor-nvim")
      mc.setup()

      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
      end

      -- Add a cursor at the next match of the word or selection. This shadows
      -- <C-d>, which scrolls half a page down; <C-f> and <PageDown> remain.
      map({ "n", "x" }, "<C-d>", function()
        mc.matchAddCursor(1)
      end, "Add cursor at next match")

      -- Leave the current match behind. VSCode spells this <C-k><C-d>.
      map({ "n", "x" }, "<C-S-d>", function()
        mc.matchSkipCursor(1)
      end, "Skip to next match")

      -- Every match in the buffer at once.
      map({ "n", "x" }, "<C-S-l>", mc.matchAllAddCursors, "Add cursor at every match")

      -- A column of cursors.
      map({ "n", "x" }, "<C-A-Up>", function()
        mc.lineAddCursor(-1)
      end, "Add cursor above")
      map({ "n", "x" }, "<C-A-Down>", function()
        mc.lineAddCursor(1)
      end, "Add cursor below")

      -- Place cursors with the mouse. VSCode uses Alt+click; the plugin's own
      -- default is Ctrl+click. Both are bound, so either habit works.
      for _, mod in ipairs({ "C", "M" }) do
        map("n", "<" .. mod .. "-LeftMouse>", mc.handleMouse, "Add cursor at click")
        map("n", "<" .. mod .. "-LeftDrag>", mc.handleMouseDrag, "Extend cursor by drag")
        map("n", "<" .. mod .. "-LeftRelease>", mc.handleMouseRelease, "Finish cursor drag")
      end

      -- Park the extra cursors without losing them.
      map({ "n", "x" }, "<C-q>", mc.toggleCursor, "Toggle cursors")

      -- These apply only while more than one cursor exists, so they can
      -- overlap with mappings that matter the rest of the time.
      mc.addKeymapLayer(function(layer)
        layer({ "n", "x" }, "<C-Left>", mc.prevCursor, "Previous cursor")
        layer({ "n", "x" }, "<C-Right>", mc.nextCursor, "Next cursor")
        layer("n", "<esc>", function()
          if not mc.cursorsEnabled() then
            mc.enableCursors()
          else
            mc.clearCursors()
          end
        end, "Clear cursors")
      end)

      -- The theme hotreload clears every highlight and re-fires ColorScheme,
      -- so define these there rather than once at startup.
      local function set_highlights()
        local hl = vim.api.nvim_set_hl
        hl(0, "MultiCursorCursor", { link = "Cursor" })
        hl(0, "MultiCursorVisual", { link = "Visual" })
        hl(0, "MultiCursorSign", { link = "SignColumn" })
        hl(0, "MultiCursorMatchPreview", { link = "Search" })
        hl(0, "MultiCursorDisabledCursor", { reverse = true })
        hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
        hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
      end

      vim.api.nvim_create_autocmd("ColorScheme", { callback = set_highlights })
      set_highlights()
    end,
  },
}
