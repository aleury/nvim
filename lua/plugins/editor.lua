require("guess-indent").setup({})

-- Text objects, surround, auto-pairs
require("mini.ai").setup({ n_lines = 500 })
require("mini.surround").setup()
require("mini.pairs").setup()

-- Use bgrep/bfd instead of rg/fd for searching.
-- snacks decides which flags to send by checking for the names "rg"/"fd", so it
-- still builds rg/fd flags (bgrep/bfd accept them). Every search starts in one
-- function, and this patch only changes the program that runs there. `rg` and
-- `fd` in your shell are not affected.
local search_tools = { rg = "bgrep", fd = "bfd" }
local unsupported = { bfd = { ["--path-separator"] = 1 } } -- flag -> number of values it takes
do
  local proc = require("snacks.picker.source.proc")
  local orig = proc.proc
  proc.proc = function(opts, ctx)
    local tool = search_tools[opts.cmd]
    if tool and vim.fn.executable(tool) == 1 then
      local args, skip, drop = {}, 0, unsupported[tool] or {}
      for _, a in ipairs(opts.args or {}) do
        if skip > 0 then
          skip = skip - 1
        elseif drop[a] then
          skip = drop[a]
        else
          args[#args + 1] = a
        end
      end
      opts = vim.tbl_extend("force", opts, { cmd = tool, args = args })
    end
    return orig(opts, ctx)
  end
end

-- :grep uses bgrep too
if vim.fn.executable("bgrep") == 1 then
  vim.o.grepprg = "bgrep --vimgrep --smart-case --hidden"
  vim.o.grepformat = "%f:%l:%c:%m"
end

-- Snacks: picker, file tree, terminal, notifications, indent guides
require("snacks").setup({
  bigfile = { enabled = true },
  quickfile = { enabled = true },
  input = { enabled = true },
  notifier = { enabled = true },
  indent = { enabled = true, animate = { enabled = false } },
  words = { enabled = true },
  explorer = { enabled = true, replace_netrw = true },
  picker = {
    enabled = true,
    sources = {
      explorer = { layout = { layout = { position = "left" } } },
      files = { hidden = true },
      grep = { hidden = true },
    },
  },
  terminal = { enabled = true },
  lazygit = { enabled = true },
  -- Start screen (shown when you run `nvim` with no file)
  dashboard = {
    enabled = true,
    preset = {
      header = "N E O V I M",
      keys = {
        { key = "f", desc = "Find file            <space><space>", action = ":lua Snacks.picker.smart()" },
        { key = "g", desc = "Grep project         <space>/", action = ":lua Snacks.picker.grep()" },
        { key = "r", desc = "Recent files         <space>fr", action = ":lua Snacks.picker.recent()" },
        { key = "e", desc = "File tree            <space>e", action = ":lua Snacks.explorer()" },
        { key = "n", desc = "New file", action = ":ene | startinsert" },
        { key = "?", desc = "Cheat sheet          <space>?", action = ":lua OpenCheatSheet()" },
        { key = "c", desc = "Edit config          <space>fc", action = ":lua Snacks.picker.files({ cwd = vim.fn.stdpath('config') })" },
        { key = "u", desc = "Update plugins       :PackUpdate", action = ":PackUpdate" },
        { key = "q", desc = "Quit", action = ":qa" },
      },
    },
    sections = {
      { section = "header" },
      { section = "keys", gap = 1, padding = 1 },
      { title = "Tip: press <space> and wait to see every command", align = "center", padding = 1 },
      { section = "recent_files", title = "Recent files", limit = 6, padding = 1, cwd = true },
    },
  },
})

-- Cheat sheet: ~/.config/nvim/KEYS.md in a floating window. Press q to close it.
function OpenCheatSheet()
  Snacks.win({
    file = vim.fn.stdpath("config") .. "/KEYS.md",
    width = 0.7,
    height = 0.85,
    border = "rounded",
    title = " Cheat sheet (q to close) ",
    title_pos = "center",
    wo = { wrap = true, conceallevel = 2, spell = false, number = false, relativenumber = false },
    bo = { modifiable = false, filetype = "markdown" },
  })
end

local map = vim.keymap.set

-- Find / search (similar to Zed's cmd-p, cmd-shift-f)
map("n", "<leader><space>", function() Snacks.picker.smart() end, { desc = "Find files (smart)" })
map("n", "<leader>ff", function() Snacks.picker.files() end, { desc = "Files" })
map("n", "<leader>fr", function() Snacks.picker.recent() end, { desc = "Recent files" })
map("n", "<leader>fb", function() Snacks.picker.buffers() end, { desc = "Buffers" })
map("n", "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, { desc = "Config files" })
map("n", "<leader>/", function() Snacks.picker.grep() end, { desc = "Grep project" })
map("n", "<leader>sg", function() Snacks.picker.grep() end, { desc = "Grep project" })
map("n", "g/", function() Snacks.picker.grep() end, { desc = "Grep project (Zed)" })
map("n", "<leader>?", OpenCheatSheet, { desc = "Cheat sheet" })
map({ "n", "x" }, "<leader>sw", function() Snacks.picker.grep_word() end, { desc = "Grep word / selection" })
map("n", "<leader>sb", function() Snacks.picker.lines() end, { desc = "Search buffer" })
map("n", "<leader>sd", function() Snacks.picker.diagnostics() end, { desc = "Diagnostics" })
map("n", "<leader>sh", function() Snacks.picker.help() end, { desc = "Help" })
map("n", "<leader>sk", function() Snacks.picker.keymaps() end, { desc = "Keymaps" })
map("n", "<leader>sr", function() Snacks.picker.resume() end, { desc = "Resume last search" })
map("n", "<leader>st", function() Snacks.picker.todo_comments() end, { desc = "TODOs" })
map("n", "<leader>ss", function() Snacks.picker.lsp_symbols() end, { desc = "Symbols (buffer)" })
map("n", "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, { desc = "Symbols (workspace)" })
map("n", "<leader>sn", function() Snacks.picker.notifications() end, { desc = "Notifications" })
map("n", "<leader>:", function() Snacks.picker.command_history() end, { desc = "Command history" })

-- Git
map("n", "<leader>gg", function() Snacks.picker.git_status() end, { desc = "Git status" })
map("n", "<leader>gl", function() Snacks.picker.git_log() end, { desc = "Git log" })
map("n", "<leader>gB", function() Snacks.gitbrowse() end, { desc = "Open in browser" })
map("n", "<leader>gz", function() Snacks.lazygit() end, { desc = "Lazygit" })
map("n", "<leader>gZ", function() Snacks.lazygit.log_file() end, { desc = "Lazygit file log" })

-- File tree on the left (like Zed's project panel)
map("n", "<leader>e", function() Snacks.explorer() end, { desc = "File explorer" })

-- Fish terminal on the right (like Zed's terminal dock)
local function term()
  Snacks.terminal.toggle("fish", { win = { position = "right", width = 0.4 } })
end
map({ "n", "t" }, "<C-/>", term, { desc = "Toggle terminal" })
map({ "n", "t" }, "<C-_>", term, { desc = "which_key_ignore" }) -- some terminals send <C-_> for <C-/>

-- Buffers
map("n", "<leader>bd", function() Snacks.bufdelete() end, { desc = "Delete buffer" })
map("n", "<leader>bo", function() Snacks.bufdelete.other() end, { desc = "Delete other buffers" })
map("n", "]]", function() Snacks.words.jump(1, true) end, { desc = "Next reference" })
map("n", "[[", function() Snacks.words.jump(-1, true) end, { desc = "Prev reference" })

-- Sticky function/module header at the top of the window
require("treesitter-context").setup({ max_lines = 3 })
