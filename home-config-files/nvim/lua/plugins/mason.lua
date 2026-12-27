return {
  "mason-org/mason.nvim",
  -- Extends LazyVim's list; missing tools are installed when mason.nvim loads
  opts = { ensure_installed = { "goimports", "gofumpt" } },
}
