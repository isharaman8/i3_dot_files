# Dotfiles

Backup copies of the live configs. The live files are the source of truth.

| Repo folder | Live location |
|---|---|
| `home-config-files/` | `~/.config/` (selected folders) |
| `home-bin-files/` | `~/bin/` |
| `home-local-bin-files/` | `~/.local/bin/` |
| `home-local-share-files/` | `~/.local/share/` (`archlinux-logout` only) |

## Always commit changes

After every change to a tracked config, without waiting to be asked:

1. Edit the live file, and check it works (for i3: `i3 -C`, then `i3-msg reload`).
2. Copy it to the matching path in this repo.
3. Commit it with a short message saying what changed.

- Stage only the files you changed. Don't use `git add .` or `git add -A`.
- Never commit private keys, tokens or passwords.
- Don't push unless asked. `~/bin/update-dotfiles` commits everything and pushes when it runs.
