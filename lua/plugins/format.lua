-- Format on save with conform.nvim. Languages not listed here use the LSP formatter.
-- :FormatToggle turns it off globally. :FormatToggle! turns it off for the current buffer.

require("conform").setup({
  notify_on_error = true,
  formatters_by_ft = {
    elixir = { "mix" },
    eelixir = { "mix" },
    heex = { "mix" },
    rust = { "rustfmt" },
    -- Scala: Metals does it (scalafmt, using the project's .scalafmt.conf)
    -- Blood: no formatter yet (`blood lint --fix` applies lint fixes)
    -- Haskell: hls does it (ormolu/fourmolu, depending on your project's hls config)
    ocaml = { "ocamlformat" },
    ocaml_interface = { "ocamlformat" },
    -- Python: same order as Zed: organize imports, fix, format
    python = { "ruff_organize_imports", "ruff_fix", "ruff_format" },
    fish = { "fish_indent" },
    lua = { "stylua" },
    markdown = { "prettier" },
  },
  default_format_opts = { lsp_format = "fallback" },
  format_on_save = function(buf)
    if vim.g.disable_autoformat or vim.b[buf].disable_autoformat then return end
    -- Zed has YAML format on save turned off
    if vim.bo[buf].filetype == "yaml" then return end
    return { timeout_ms = 2000 }
  end,
})

vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

vim.keymap.set({ "n", "x" }, "<leader>cf", function()
  require("conform").format({ async = true })
end, { desc = "Format" })

vim.api.nvim_create_user_command("FormatToggle", function(args)
  if args.bang then
    vim.b.disable_autoformat = not vim.b.disable_autoformat
    vim.notify("Format on save (buffer): " .. (vim.b.disable_autoformat and "off" or "on"))
  else
    vim.g.disable_autoformat = not vim.g.disable_autoformat
    vim.notify("Format on save: " .. (vim.g.disable_autoformat and "off" or "on"))
  end
end, { bang = true, desc = "Toggle format on save" })

vim.keymap.set("n", "<leader>uf", "<cmd>FormatToggle<CR>", { desc = "Toggle format on save" })
