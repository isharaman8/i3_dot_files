# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

Personal Neovim config built on [LazyVim](https://lazyvim.github.io). Most behaviour comes from LazyVim's defaults, not from this directory; the files here only add to or override them. Not a git repository, so there is no history to revert to.

## Commands

There is no build or test suite. `stylua` is not on `PATH`; use the Mason copy (settings in `stylua.toml`):

```sh
~/.local/share/nvim/mason/bin/stylua --check .    # drop --check to format
nvim --headless -c 'lua vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy" }); vim.wait(1500)' -c qa    # smoke test: prints startup errors/warnings
```

Headless Neovim never fires `VeryLazy` on its own, so without that `exec_autocmds` call `lua/config/keymaps.lua` and `autocmds.lua` are not loaded. Plugins that load on other events need a file argument or `require("lazy").load({ plugins = { ... } })` to be exercised.

## Architecture

- `init.lua` → `lua/config/lazy.lua` bootstraps lazy.nvim, then imports `lazyvim.plugins` followed by every file in `lua/plugins/`.
- `lua/config/{options,keymaps,autocmds}.lua` are loaded by LazyVim by name (options before lazy.nvim, the others on `VeryLazy`); nothing here requires them. The global `LazyVim` is available in them.
- LazyVim extras are enabled in `lazyvim.json` (managed by `:LazyExtras`), not in `lua/config/lazy.lua`. Currently neo-tree and util.dot.
- To see what a spec is overriding, read the installed defaults in `~/.local/share/nvim/lazy/LazyVim/lua/lazyvim/plugins/`.

Specs for the same plugin are merged across LazyVim and `lua/plugins/`: `opts` tables are deep-merged and `opts` functions can mutate the inherited table, but `config` **replaces** LazyVim's function entirely.

## Current overrides that differ from stock LazyVim

- **LSP** (`lua/plugins/lsp.lua`) defines `config`, so LazyVim's own LSP setup does not run: `opts.servers` is ignored, and LazyVim's LSP keymaps, Mason server auto-install and LSP formatter registration are absent. Servers are set up by hand through `lspconfig.<server>.setup()`, so new ones must be added there, and their binaries must be installed separately. `lua_ls` is not configured. `tsserver` is a deprecated alias that resolves to `ts_ls`.
- **Completion**: `lua/plugins/cmp.lua` adds nvim-cmp by hand instead of using the `coding.nvim-cmp` extra, so LazyVim's default blink.cmp is still enabled and both load on `InsertEnter`. LSP capabilities come from `cmp_nvim_lsp`.
- **Formatting** (`lua/plugins/conform.lua`): LazyVim does format-on-save itself (`vim.g.autoformat`). It warns about and discards `opts.format_on_save`, which means the `pnpm prettier` command nested inside it has no effect. Custom formatters belong in top-level `opts.formatters`; `formatters_by_ft` works as written. Formatter binaries are installed through `ensure_installed` in `lua/plugins/mason.lua`, which currently lists only the Go ones.
- **Linting** (`lua/plugins/lint.lua`): nvim-lint runs `golangcilint` on Go files using the pacman-installed `golangci-lint`, not a Mason copy. The `condition` hook also sets the linter's `cwd`, `PWD` and target for each file, because golangci-lint exits with code 7 when run from a different module than the file's, or when `PWD` is a symlinked path (`~/Downloads` → `/data/Downloads`) that doesn't match the target. It reads files from disk, so results reflect the last save. Compile errors are attached to line 1 of the package's first file, so they often don't show in the file that has them; rely on `gopls` for those.
- **Colorscheme** is `carbonfox` from nightfox.nvim (the "gruvbox" comments are stale).

## Lockfile

As of 2026-12-27 `lazy-lock.json` is out of step with what is installed (33 of 41 plugins differ). It pins nvim-treesitter to the old `master` branch, while the installed LazyVim requires `main`. Avoid `:Lazy restore` until the lockfile has been regenerated, because it would downgrade plugins to those older pins.
