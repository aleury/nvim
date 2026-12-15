-- Colorscheme: Rex's themes, mapped onto Catppuccin's palette so that its
-- plugin highlights still apply. Colors come from
-- /Applications/Rex.app/.../SuperUI_SuperDesignTokens.bundle/.../themes.json
--   dark  -> "Ink Meridian" (replaces mocha)
--   light -> "Merino Light" (replaces latte)
-- Neovim asks the terminal for its background color and picks dark or light from the answer.
require("catppuccin").setup({
  flavour = "auto",
  background = { dark = "mocha", light = "latte" },
  color_overrides = {
    mocha = { -- Ink Meridian
      rosewater = "#e9c78c",
      flamingo = "#ec8b97",
      pink = "#bda3ec",
      mauve = "#a687e0",
      red = "#de6e7c",
      maroon = "#ec8b97",
      peach = "#e6977a", -- Rex has no orange, so this blends its red and yellow
      yellow = "#d9b06e",
      green = "#7cbf8e",
      teal = "#87cee2",
      sky = "#67b7cf",
      sapphire = "#6f96e8",
      blue = "#83a8f2", -- Rex accent / cursor
      lavender = "#8db0f2",
      text = "#ccd6ea",
      subtext1 = "#bcc7dc",
      subtext0 = "#aab8d0",
      overlay2 = "#949eb3",
      overlay1 = "#848d9f",
      overlay0 = "#677081",
      surface2 = "#434a5a",
      surface1 = "#2f3645",
      surface0 = "#202734",
      base = "#101623",
      mantle = "#171d29",
      crust = "#0b101a",
    },
    latte = { -- Merino Light
      rosewater = "#c47a00",
      flamingo = "#a40e26",
      pink = "#bf3989",
      mauve = "#8250df",
      red = "#cf222e",
      maroon = "#a40e26",
      peach = "#bc4c00",
      yellow = "#9d5c00",
      green = "#116329",
      teal = "#1b7c83",
      sky = "#3192aa",
      sapphire = "#218bff",
      blue = "#0969da",
      lavender = "#a475f9",
      text = "#1f2328",
      subtext1 = "#3a414a",
      subtext0 = "#57606a",
      overlay2 = "#696d71",
      overlay1 = "#878a8e",
      overlay0 = "#a0a6ad",
      surface2 = "#d1d2d5",
      surface1 = "#e7e9eb",
      surface0 = "#eceef2",
      base = "#ffffff",
      mantle = "#f6f7f9",
      crust = "#eceef2",
    },
  },
  highlight_overrides = {
    mocha = function() return { Visual = { bg = "#26365a" } } end, -- Rex selection color
    latte = function() return { Visual = { bg = "#b6d8ff" } } end,
  },
  integrations = {
    blink_cmp = true,
    diffview = true,
    fidget = true,
    gitsigns = true,
    mason = true,
    mini = { enabled = true },
    snacks = { enabled = true },
    treesitter_context = true,
    which_key = true,
    lsp_trouble = true,
  },
})
vim.cmd.colorscheme("catppuccin")

-- Icons. Without a Nerd Font, use ASCII.
require("mini.icons").setup({ style = vim.g.have_nerd_font and "glyph" or "ascii" })
MiniIcons.mock_nvim_web_devicons()

-- Statusline
local statusline = require("mini.statusline")
statusline.setup({ use_icons = vim.g.have_nerd_font })
statusline.section_location = function() return "%2l:%-2v" end

-- Key hints
local wk = require("which-key")
wk.setup({
  preset = "helix",
  delay = 300,
  icons = { mappings = vim.g.have_nerd_font },
})
wk.add({
  { "<leader>b", group = "buffer" },
  { "<leader>c", group = "code" },
  { "<leader>f", group = "find" },
  { "<leader>g", group = "git" },
  { "<leader>p", group = "plugins" },
  { "<leader>s", group = "search" },
  { "<leader>u", group = "toggle" },
  { "<leader>x", group = "diagnostics" },
  { "gr", group = "lsp" },
})

-- Git signs in the gutter, plus hunk actions
require("gitsigns").setup({
  signs = {
    add = { text = "+" },
    change = { text = "~" },
    delete = { text = "_" },
    topdelete = { text = "‾" },
    changedelete = { text = "~" },
  },
  -- Author, date and message at the end of the current line (like GitLens)
  current_line_blame = true,
  current_line_blame_opts = { delay = 500 },
  current_line_blame_formatter = "<author>, <author_time:%R> · <summary>",
  on_attach = function(buf)
    local gs = require("gitsigns")
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
    end
    map("n", "]h", function() gs.nav_hunk("next") end, "Next hunk")
    map("n", "[h", function() gs.nav_hunk("prev") end, "Prev hunk")
    -- ]c / [c like Zed. In diff mode they keep Vim's built-in behavior.
    map("n", "]c", function()
      if vim.wo.diff then return vim.cmd.normal({ "]c", bang = true }) end
      gs.nav_hunk("next")
    end, "Next hunk")
    map("n", "[c", function()
      if vim.wo.diff then return vim.cmd.normal({ "[c", bang = true }) end
      gs.nav_hunk("prev")
    end, "Prev hunk")
    map({ "n", "x" }, "<leader>gs", ":Gitsigns stage_hunk<CR>", "Stage hunk")
    map({ "n", "x" }, "<leader>gr", ":Gitsigns reset_hunk<CR>", "Reset hunk")
    map("n", "<leader>gp", gs.preview_hunk_inline, "Preview hunk")
    map("n", "<leader>gb", function() gs.blame_line({ full = true }) end, "Blame line")
    map("n", "<leader>gd", gs.diffthis, "Diff file")
    map("n", "<leader>ub", gs.toggle_current_line_blame, "Toggle inline blame")
  end,
})

-- Diffview: side-by-side diffs and file history. Close it with :DiffviewClose or q.
require("diffview").setup({
  keymaps = {
    view = { { "n", "q", "<cmd>DiffviewClose<CR>", { desc = "Close diffview" } } },
    file_panel = { { "n", "q", "<cmd>DiffviewClose<CR>", { desc = "Close diffview" } } },
    file_history_panel = { { "n", "q", "<cmd>DiffviewClose<CR>", { desc = "Close diffview" } } },
  },
})
vim.keymap.set("n", "<leader>gv", "<cmd>DiffviewOpen<CR>", { desc = "Diff view (working tree)" })
vim.keymap.set("n", "<leader>gf", "<cmd>DiffviewFileHistory %<CR>", { desc = "File history" })
vim.keymap.set("n", "<leader>gF", "<cmd>DiffviewFileHistory<CR>", { desc = "Repo history" })
vim.keymap.set("x", "<leader>gf", ":DiffviewFileHistory<CR>", { desc = "Selection history" })

-- Fugitive: :Git <anything>. Full-file blame; press Enter on a line to open its commit.
vim.keymap.set("n", "<leader>gA", "<cmd>Git blame<CR>", { desc = "Blame file" })

require("todo-comments").setup({
  signs = false,
  search = {
    command = "bgrep",
    args = { "--color=never", "--no-heading", "--with-filename", "--line-number", "--column" },
  },
})

-- Diagnostics / symbols panel
require("trouble").setup({})
vim.keymap.set("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", { desc = "Diagnostics (project)" })
vim.keymap.set("n", "<leader>xb", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", { desc = "Diagnostics (buffer)" })
vim.keymap.set("n", "<leader>cs", "<cmd>Trouble symbols toggle focus=false win.position=left<CR>", { desc = "Symbols outline" })
vim.keymap.set("n", "<leader>xt", "<cmd>Trouble todo toggle<CR>", { desc = "TODOs" })
