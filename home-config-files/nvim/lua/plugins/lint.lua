return {
  "mfussenegger/nvim-lint",
  opts = {
    linters_by_ft = {
      go = { "golangcilint" }, -- uses the system golangci-lint (pacman)
    },
    linters = {
      golangcilint = {
        -- LazyVim calls this right before each run. By default nvim-lint runs golangci-lint from Neovim's cwd,
        -- which fails with exit code 7 when the file belongs to a different module. Run from the file's directory.
        condition = function(ctx)
          -- Skips unsaved files, and read-only ones such as the standard library and module cache
          if vim.fn.filewritable(ctx.filename) ~= 1 then
            return false
          end
          local linter = require("lint").linters.golangcilint
          linter.cwd = ctx.dirname
          -- Go trusts an inherited $PWD, which may be a symlinked path (e.g. ~/Downloads) that doesn't match the target.
          -- nvim-lint replaces the whole environment when `env` is set, so pass everything through.
          linter.env = vim.tbl_extend("force", vim.fn.environ(), { PWD = ctx.dirname })
          -- The last argument is the target: the whole package inside a module, otherwise just the file
          linter.args[#linter.args] = vim.fs.root(ctx.filename, "go.mod") and ctx.dirname or ctx.filename
          return true
        end,
      },
    },
  },
}
