# configs

Personal dotfiles + bootstrap for a fresh machine: shell, git, tmux, Neovim,
and Claude Code.

## New machine

```bash
git clone https://github.com/losullivanTT/configs.git ~/configs
~/configs/install.sh
exec $SHELL -l        # reload shell
claude                # then /login to authenticate
```

`install.sh` symlinks the configs into place (backing up anything it would
overwrite) and installs Neovim, Node (via nvm), and Claude Code if they're
missing. Re-running it is safe (idempotent). Use `--links` to only symlink the
configs and skip tool installs.

## Layout

| Path                  | Symlinked to            |
|-----------------------|-------------------------|
| `home/.bashrc` etc.   | `~/.bashrc` etc.        |
| `config/nvim/`        | `~/.config/nvim`        |
| `claude/settings*.json` | `~/.claude/`          |

Neovim plugins are pinned in `config/nvim/lazy-lock.json` and restored to those
exact versions on install (`:Lazy restore`).

## Not included (by design)

Secrets and machine state are never committed: `~/.git-credentials`, `~/.ssh`,
`~/.npmrc`, `~/.claude/.credentials.json`, and Claude session/history/cache.
Re-authenticate Claude with `/login` and re-add your git/SSH credentials on each
new machine.

## Editing

After `install.sh`, the live configs are symlinks into this repo — edit them in
place (e.g. `nvim ~/.config/nvim/init.lua`), then commit & push from `~/configs`.
