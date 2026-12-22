-- Blood: `blood lsp` (installed with the Blood toolchain in ~/.blood/bin).
-- nvim-lspconfig has no Blood config yet, so this is the whole config, not an override.
-- The server offers hover, definition, document/workspace symbols and folding ranges.
-- No formatting or completion yet.

return {
  cmd = { "blood", "lsp" },
  filetypes = { "blood" },
  root_markers = { "workspace.blood", "package.blood", ".git" },
}
