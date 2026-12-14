-- Unison language server, served by a running `ucm`.
-- Merged on top of nvim-lspconfig's lsp/unison.lua, which provides filetypes and root_dir.

local port = tonumber(vim.env.UNISON_LSP_PORT) or 5757

return {
  -- Connect over TCP directly. nvim-lspconfig's default runs `nc localhost 5757` to forward
  -- the connection, which Neovim 0.12 doesn't need. Start ucm before opening .u files.
  cmd = vim.lsp.rpc.connect("127.0.0.1", port),

  -- ucm advertises semantic tokens but has no handler for them. Neovim requests them on
  -- every edit, and each request fails with
  -- "LspProcessingLog (MissingHandler ... SemanticTokensFull)" (shown as an alert).
  -- Cause: the Haskell `lsp` library advertised the capability unconditionally.
  -- Fixed upstream in https://github.com/haskell/lsp/pull/640 (merged May 2026, not
  -- released yet). Remove this once ucm ships with that fix. Tree-sitter still highlights Unison.
  on_init = function(client)
    client.server_capabilities.semanticTokensProvider = nil
  end,

  -- ucm requests its "unison" settings section. Without one, Neovim answers null, which ucm
  -- logs as "ConfigurationParseError ... expected Object, but encountered Null".
  settings = { unison = vim.empty_dict() },
}
