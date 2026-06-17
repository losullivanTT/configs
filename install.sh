#!/usr/bin/env bash
# Bootstrap a fresh machine: symlink configs into place, then install
# Neovim, Node (via nvm), and Claude Code if they're missing.
#
#   git clone https://github.com/losullivanTT/configs.git ~/configs
#   ~/configs/install.sh            # everything
#   ~/configs/install.sh --links    # only symlink configs (no tool installs)
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LINKS_ONLY=0
[ "${1:-}" = "--links" ] && LINKS_ONLY=1

log() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarn:\033[0m %s\n' "$*" >&2; }

# Symlink SRC -> DEST, backing up any existing real file/dir first.
link() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    return
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    local bak="$dest.backup.$(date +%Y%m%d-%H%M%S)"
    warn "backing up existing $dest -> $bak"
    mv "$dest" "$bak"
  fi
  ln -s "$src" "$dest"
  log "linked $dest"
}

# ---------- configs ----------
log "linking dotfiles"
for f in "$REPO"/home/.*; do
  base="$(basename "$f")"
  case "$base" in . | ..) continue ;; esac
  [ -f "$f" ] || continue
  link "$f" "$HOME/$base"
done

log "linking neovim config"
link "$REPO/config/nvim" "$HOME/.config/nvim"

log "linking claude settings"
link "$REPO/claude/settings.json" "$HOME/.claude/settings.json"
link "$REPO/claude/settings.local.json" "$HOME/.claude/settings.local.json"

if [ "$LINKS_ONLY" = 1 ]; then
  log "links done (--links); skipping tool installs"
  exit 0
fi

# ---------- tools ----------
# Neovim: download the official static build (apt's is too old for lazy.nvim).
if ! command -v nvim >/dev/null 2>&1; then
  log "installing neovim"
  arch="$(uname -m)"
  case "$arch" in
    x86_64) nvtar="nvim-linux-x86_64" ;;
    aarch64|arm64) nvtar="nvim-linux-arm64" ;;
    *) warn "unknown arch $arch; install neovim manually"; nvtar="" ;;
  esac
  if [ -n "$nvtar" ]; then
    mkdir -p "$HOME/.local/bin" "$HOME/.local/opt"
    url="https://github.com/neovim/neovim/releases/latest/download/${nvtar}.tar.gz"
    if curl -fL "$url" -o /tmp/nvim.tar.gz; then
      rm -rf "$HOME/.local/opt/$nvtar"
      tar -xzf /tmp/nvim.tar.gz -C "$HOME/.local/opt"
      ln -sf "$HOME/.local/opt/$nvtar/bin/nvim" "$HOME/.local/bin/nvim"
      log "neovim -> ~/.local/bin/nvim"
    else
      warn "neovim download failed; install manually"
    fi
  fi
else
  log "neovim already installed ($(nvim --version | head -1))"
fi

# Node via nvm (matches ~/.bashrc which sources $NVM_DIR).
export NVM_DIR="$HOME/.nvm"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  log "installing nvm"
  curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash || warn "nvm install failed"
fi
# shellcheck disable=SC1091
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
if command -v nvm >/dev/null 2>&1 && ! command -v node >/dev/null 2>&1; then
  log "installing node LTS"
  nvm install --lts && nvm alias default 'lts/*'
fi

# Claude Code.
if ! command -v claude >/dev/null 2>&1; then
  if command -v npm >/dev/null 2>&1; then
    log "installing Claude Code"
    npm install -g @anthropic-ai/claude-code || warn "claude install failed"
  else
    warn "npm not on PATH; open a new shell and run: npm install -g @anthropic-ai/claude-code"
  fi
else
  log "claude already installed ($(claude --version))"
fi

# Sync neovim plugins headlessly (lazy.nvim, pinned by lazy-lock.json).
if command -v nvim >/dev/null 2>&1; then
  log "syncing neovim plugins"
  nvim --headless "+Lazy! restore" +qa 2>/dev/null || warn "plugin sync hiccup; run :Lazy sync in nvim"
fi

cat <<'DONE'

==> Done. Next steps:
  - Open a new shell (or: source ~/.bashrc)
  - Authenticate Claude:  claude   (then /login)
  - Open neovim:          nvim     (plugins restore on first launch)
DONE
