#!/usr/bin/env zsh
# Bootstrap a Mac from this repo. Safe to run again.
#
#   git clone https://github.com/premdasvm/dotfiles ~/dotfiles && ~/dotfiles/install.sh
#
# Options: --no-agent  skip the background sync agent
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
INSTALL_AGENT=1
[[ "${1:-}" == "--no-agent" ]] && INSTALL_AGENT=0

# --- Homebrew ---
if ! command -v brew &>/dev/null; then
  echo "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

echo "Installing packages from Brewfile..."
brew bundle --file="$DOTFILES_DIR/Brewfile"

# --- Zap (zsh plugin manager) ---
if [[ ! -f "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh" ]]; then
  echo "Installing Zap..."
  zsh <(curl -s https://raw.githubusercontent.com/zap-zsh/zap/master/install.zsh) --branch release-v1 --keep
fi

# --- Stow packages ---
cd "$DOTFILES_DIR"   # so stow reads .stowrc (--target=~ --no-folding)
packages=(${(f)"$(find . -mindepth 1 -maxdepth 1 -type d ! -name '.*' -exec basename {} \; | sort)"})

# Move real files that would block a link out of the way, keeping a backup.
echo "Checking for conflicts..."
conflicts=$(stow --no --verbose $packages 2>&1 \
  | awk '/cannot stow .* over existing target/ { for (i=1;i<=NF;i++) if ($i=="target") print $(i+1) }' \
  | sed 's/ since$//')
if [[ -n "$conflicts" ]]; then
  echo "Backing up conflicting files to: $BACKUP_DIR"
  while IFS= read -r rel; do
    [[ -z "$rel" ]] && continue
    mkdir -p "$(dirname "$BACKUP_DIR/$rel")"
    mv "$HOME/$rel" "$BACKUP_DIR/$rel"
    echo "  ~/$rel"
  done <<< "$conflicts"
fi

echo "Stowing: ${packages[*]}"
stow --restow $packages

# --- Secret scan on every commit (the repo is public) ---
git -C "$DOTFILES_DIR" config core.hooksPath .githooks

# --- Background sync ---
if (( INSTALL_AGENT )); then
  DOTFILES="$DOTFILES_DIR" "$HOME/.local/bin/dots" agent install
fi

echo
echo "Done. Restart your shell, then run: dots doctor"
echo "Put secrets and machine-only settings in ~/.zshrc.local (never committed)."
