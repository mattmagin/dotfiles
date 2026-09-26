-- VSCode-shaped keybindings layered over the LazyVim defaults.
-- Each mapping stands alone: delete any line that gets in the way.
--
-- Ctrl+Shift and Ctrl+punctuation keys only reach Neovim through the kitty
-- keyboard protocol. Ghostty speaks it; inside tmux the pane also needs
-- `extended-keys on` and an `extkeys` terminal feature for $TERM.

local M = {}

local function map(mode, lhs, rhs, desc, opts)
  opts = vim.tbl_extend("force", { silent = true, desc = desc }, opts or {})
  vim.keymap.set(mode, lhs, rhs, opts)
end

function M.setup()
  -- Quick open. Insert mode is left alone so blink.cmp keeps <C-p> for
  -- walking up the completion menu.
  map({ "n", "v" }, "<C-p>", function()
    Snacks.picker.files()
  end, "Go to file")

  -- New file. VSCode opens an untitled buffer and asks for the name when you
  -- save; a terminal has no save dialog, so ask up front. Missing parent
  -- directories are created. Insert mode is left alone, so <C-n> keeps
  -- walking down the completion menu.
  map({ "n", "v" }, "<C-n>", function()
    local dir = vim.fn.expand("%:p:h")
    if dir == "" or vim.bo.buftype ~= "" then
      dir = assert(vim.uv.cwd())
    end
    vim.ui.input({ prompt = "New file: ", default = "", completion = "file" }, function(name)
      if not name or name:match("^%s*$") then
        return
      end
      local path = vim.fs.normalize(vim.fs.joinpath(dir, vim.trim(name)))
      vim.fn.mkdir(vim.fs.dirname(path), "p")
      vim.cmd.edit(vim.fn.fnameescape(path))
      vim.cmd.write()
    end)
  end, "New file")

  -- Command palette.
  map({ "n", "i", "v" }, "<C-S-p>", function()
    Snacks.picker.commands()
  end, "Command palette")

  -- Find in the current file. This shadows <C-f>, which scrolls a page
  -- forward; <PageDown> still does that. <esc> clears the highlight, as it
  -- already did. The mapping is not silent, or the / prompt would not show.
  map("n", "<C-f>", "/", "Find in file", { silent = false })

  -- From a selection, search for the selected text, the way VSCode seeds its
  -- find box. \V is very-nomagic, so punctuation in the selection is literal.
  map("x", "<C-f>", function()
    local saved = vim.fn.getreg("v")
    vim.cmd([[noautocmd normal! "vy]])
    local text = vim.fn.getreg("v")
    vim.fn.setreg("v", saved)
    if type(text) ~= "string" or text == "" then
      return
    end
    text = text:gsub("\n.*", "")
    vim.fn.setreg("/", "\\V" .. vim.fn.escape(text, "\\/"))
    vim.o.hlsearch = true
    pcall(vim.cmd, "normal! n")
  end, "Find selection in file")

  map("n", "<F3>", "n", "Next match", { remap = true })
  map("n", "<S-F3>", "N", "Previous match", { remap = true })

  -- Find across the project, in a sidebar. grug-far is a find-and-replace
  -- panel rather than a picker: results stay on screen grouped by file, and
  -- editing the replace line rewrites them. That is VSCode's search view.
  local function find_in_files(from_selection)
    local grug = require("grug-far")
    local opts = {
      transient = true,
      staticTitle = "Find in Files",
      windowCreationCommand = "topleft 60vsplit",
    }
    if from_selection then
      return grug.with_visual_selection(opts)
    end
    return grug.open(opts)
  end

  map("n", "<C-S-f>", function()
    find_in_files(false)
  end, "Find in files")
  map("x", "<C-S-f>", function()
    find_in_files(true)
  end, "Find selection in files")

  -- Toggle the sidebar. This shadows <C-b>, which scrolls a page back.
  map("n", "<C-b>", "<cmd>Neotree toggle<cr>", "Toggle file tree")

  -- Terminal panel. LazyVim puts this on <C-/>, which becomes comment below.
  map({ "n", "i" }, "<C-`>", function()
    Snacks.terminal()
  end, "Toggle terminal")
  map("t", "<C-`>", "<cmd>close<cr>", "Hide terminal")

  -- Comment the line or the selection. <C-_> is the legacy encoding of <C-/>,
  -- sent by terminals that do not speak the kitty keyboard protocol.
  for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
    map("n", lhs, "gcc", "Comment line", { remap = true })
    map("v", lhs, "gc", "Comment selection", { remap = true })
  end

  -- LSP actions on the keys VSCode uses for them.
  map("n", "<F2>", vim.lsp.buf.rename, "Rename symbol")
  map("n", "<F12>", function()
    Snacks.picker.lsp_definitions()
  end, "Go to definition")
  map("n", "<S-F12>", function()
    Snacks.picker.lsp_references()
  end, "Find references")
  map({ "n", "i", "v" }, "<C-.>", vim.lsp.buf.code_action, "Code action")

  -- Move the line or selection. LazyVim already binds <A-j> and <A-k>; these
  -- are the arrow-key spellings of the same thing.
  map("n", "<A-Up>", "<cmd>execute 'move .-2'<cr>==", "Move line up")
  map("n", "<A-Down>", "<cmd>execute 'move .+1'<cr>==", "Move line down")
  map("i", "<A-Up>", "<esc><cmd>execute 'move .-2'<cr>==gi", "Move line up")
  map("i", "<A-Down>", "<esc><cmd>execute 'move .+1'<cr>==gi", "Move line down")
  map("v", "<A-Up>", ":<C-u>execute \"'<,'>move '<-2\"<cr>gv=gv", "Move selection up")
  map("v", "<A-Down>", ":<C-u>execute \"'<,'>move '>+1\"<cr>gv=gv", "Move selection down")

  -- Close the buffer. Off by default: <C-w> is Vim's window prefix, and
  -- taking it costs every window split, close and navigate command.
  -- map("n", "<C-w>", function()
  --   Snacks.bufdelete()
  -- end, "Close buffer")
end

return M
