-- Same as the Zed config: run clippy on save, check only the current package
return {
  settings = {
    ["rust-analyzer"] = {
      checkOnSave = true,
      check = { command = "clippy", workspace = false },
      cargo = { allFeatures = true },
    },
  },
}
