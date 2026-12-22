-- Language servers use Neovim's built-in vim.lsp.config/enable.
-- nvim-lspconfig provides the default configs. Overrides are in ~/.config/nvim/after/lsp/<name>.lua
-- (in after/, so they take precedence over nvim-lspconfig's own lsp/ files).
--
-- Where servers come from:
--   Mason (this file): expert, ty, fish-lsp, lua-language-server, stylua, tree-sitter, marksman, prettier
--   Your toolchains:   rust-analyzer (rustup), haskell-language-server-wrapper (ghcup), ocamllsp (opam),
--                      ruff (~/.local/bin), ucm (Homebrew; LSP runs while `ucm` is open),
--                      metals (Coursier: `cs install metals`), blood (Blood installer, ~/.blood/bin)

require("mason").setup({
  -- Append, so your own toolchain binaries (rustup, ghcup, opam) take priority
  PATH = "append",
  ui = { border = "rounded" },
})

require("mason-tool-installer").setup({
  ensure_installed = {
    "expert",
    "ty",
    "fish-lsp",
    -- ocaml-lsp: install with `opam install ocaml-lsp-server`. It must be built with your switch's compiler.
    "lua-language-server",
    "stylua",
    "marksman",
    "prettier",
    "tree-sitter-cli",
  },
})

require("fidget").setup({})

vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})

vim.lsp.enable({
  "expert", -- Elixir
  "rust_analyzer", -- Rust
  "hls", -- Haskell
  "ocamllsp", -- OCaml
  "unison", -- Unison (connects to a running ucm)
  "metals", -- Scala
  "blood", -- Blood (config in after/lsp/blood.lua)
  "ty", -- Python types
  "ruff", -- Python lint/format
  "fish_lsp", -- Fish
  "lua_ls", -- Neovim config
  "marksman", -- Markdown
})

-- Neovim 0.12 draws each code lens on a virtual line above the row where the lens range starts,
-- padded to the column where it starts. rust-analyzer puts that range on the item's name, so
-- "7 references" lands between the doc comment and the item, indented to sit under the name.
-- Neovim has no option for either, so rewrite each lens range as it arrives: move it above the
-- item's comments and attributes, and to the line's indent.

-- The row to draw a lens on: the top of the comment/attribute block directly above `row`.
local function codelens_row(buf, row)
  local comment = vim.trim(vim.bo[buf].commentstring:gsub("%%s.*", ""))
  while row > 0 do
    local above = vim.trim(vim.api.nvim_buf_get_lines(buf, row - 1, row, false)[1] or "")
    local is_comment = comment ~= "" and vim.startswith(above, comment)
    local is_attribute = vim.startswith(above, "#[")
    if not (is_comment or is_attribute) then break end
    row = row - 1
  end
  return row
end

local patched_clients = {}
local function reposition_codelens(client)
  if patched_clients[client.id] then return end
  patched_clients[client.id] = true

  local request = client.request
  client.request = function(self, method, params, handler, bufnr)
    if method == "textDocument/codeLens" and handler then
      local original = handler
      handler = function(err, result, ctx, ...)
        local buf = ctx and ctx.bufnr or bufnr
        if result and buf and vim.api.nvim_buf_is_loaded(buf) then
          for _, lens in ipairs(result) do
            local row = codelens_row(buf, lens.range.start.line)
            local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ""
            lens.range.start.line = row
            lens.range.start.character = #line:match("^%s*")
          end
        end
        return original(err, result, ctx, ...)
      end
    end
    return request(self, method, params, handler, bufnr)
  end
end

-- Run the lens for the item under the cursor, wherever in its comment block the lens is drawn.
local function run_codelens()
  local pos = vim.api.nvim_win_get_cursor(0)
  vim.api.nvim_win_set_cursor(0, { codelens_row(0, pos[1] - 1) + 1, 0 })
  vim.lsp.codelens.run()
  vim.api.nvim_win_set_cursor(0, pos)
end

-- Built-in LSP keys in Neovim 0.12:
--   K hover · grn rename · gra code action · grr references · gri implementation
--   grt type definition · gO document symbols · <C-s> (insert) signature help
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user-lsp-attach", { clear = true }),
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = "LSP: " .. desc })
    end

    map("n", "gd", function() Snacks.picker.lsp_definitions() end, "Goto definition")
    map("n", "gD", vim.lsp.buf.declaration, "Goto declaration")
    map("n", "grr", function() Snacks.picker.lsp_references() end, "References")
    map("n", "gri", function() Snacks.picker.lsp_implementations() end, "Implementations")
    map("n", "grt", function() Snacks.picker.lsp_type_definitions() end, "Type definition")
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("n", "<leader>cr", vim.lsp.buf.rename, "Rename")
    map("n", "<leader>cR", function() Snacks.rename.rename_file() end, "Rename file")
    map("n", "<leader>cl", "<cmd>checkhealth vim.lsp<CR>", "LSP info")

    -- Same keys as Zed's vim mode
    map("n", "gy", function() Snacks.picker.lsp_type_definitions() end, "Type definition (Zed)")
    map("n", "gI", function() Snacks.picker.lsp_implementations() end, "Implementations (Zed)")
    map("n", "gA", function() Snacks.picker.lsp_references() end, "References (Zed)")
    map({ "n", "x" }, "g.", vim.lsp.buf.code_action, "Code action (Zed)")
    map("n", "cd", vim.lsp.buf.rename, "Rename (Zed)")
    map("n", "gs", function() Snacks.picker.lsp_symbols() end, "Symbols in file (Zed)")
    map("n", "gS", function() Snacks.picker.lsp_workspace_symbols() end, "Symbols in project (Zed)")
    map("n", "gh", vim.lsp.buf.hover, "Hover (Zed)")

    if client:supports_method("textDocument/inlayHint") then
      map("n", "<leader>uh", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = ev.buf }), { bufnr = ev.buf })
      end, "Toggle inlay hints")
    end

    if client:supports_method("textDocument/codeLens") then
      reposition_codelens(client)
      vim.lsp.codelens.enable(true, { bufnr = ev.buf })
      map("n", "<leader>cc", run_codelens, "Run code lens")
    end

    -- With ty and ruff both attached to Python buffers, take hover from ty only
    if client.name == "ruff" then client.server_capabilities.hoverProvider = false end
  end,
})
