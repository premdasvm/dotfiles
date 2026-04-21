#!/usr/bin/env zsh
set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# Install Homebrew if missing
if ! command -v brew &>/dev/null; then
  echo "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Install stow if missing
if ! command -v stow &>/dev/null; then
  echo "Installing stow..."
  brew install stow
fi

# Install Zap (zsh plugin manager) if missing
if [[ ! -f "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh" ]]; then
  echo "Installing Zap..."
  zsh <(curl -s https://raw.githubusercontent.com/zap-zsh/zap/master/install.zsh) --branch release-v1 --keep
fi

# Stow dotfiles (creates symlinks in $HOME)
echo "Stowing dotfiles..."
stow --target="$HOME" --dir="$DOTFILES_DIR" --restow .

echo "Done! Restart your shell or run: source ~/.zshrc"
