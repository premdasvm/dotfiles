#!/usr/bin/env zsh
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

# Install Homebrew if missing
if ! command -v brew &>/dev/null; then
  echo "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  # Ensure brew is on PATH for this shell session (Apple Silicon + Intel)
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
fi

# Install packages from Brewfile
if [[ -f "$DOTFILES_DIR/Brewfile" ]]; then
  echo "Installing packages from Brewfile..."
  brew bundle --file="$DOTFILES_DIR/Brewfile"
fi

# Install Zap (zsh plugin manager) if missing
if [[ ! -f "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh" ]]; then
  echo "Installing Zap..."
  zsh <(curl -s https://raw.githubusercontent.com/zap-zsh/zap/master/install.zsh) --branch release-v1 --keep
fi

# Back up any existing non-symlink files that would conflict with stow
echo "Checking for stow conflicts..."
conflicts=$(stow --target="$HOME" --dir="$DOTFILES_DIR" --no --verbose --restow . 2>&1 \
  | awk '/cannot stow .* over existing target/ { for (i=1;i<=NF;i++) if ($i=="target") print $(i+1) }' \
  | sed 's/ since$//')

if [[ -n "$conflicts" ]]; then
  echo "Backing up conflicting files to: $BACKUP_DIR"
  mkdir -p "$BACKUP_DIR"
  while IFS= read -r rel; do
    [[ -z "$rel" ]] && continue
    src="$HOME/$rel"
    dest="$BACKUP_DIR/$rel"
    mkdir -p "$(dirname "$dest")"
    mv "$src" "$dest"
    echo "  $rel -> $dest"
  done <<< "$conflicts"
fi

# Stow dotfiles (creates symlinks in $HOME)
echo "Stowing dotfiles..."
stow --target="$HOME" --dir="$DOTFILES_DIR" --restow .

echo "Done! Restart your shell or run: source ~/.zshrc"
