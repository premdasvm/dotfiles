#!/bin/bash
# Install Zap (zsh plugin manager) if it's missing.
set -euo pipefail

if [[ -f "${XDG_DATA_HOME:-$HOME/.local/share}/zap/zap.zsh" ]]; then
  exit 0
fi

echo "Installing Zap..."
zsh <(curl -s https://raw.githubusercontent.com/zap-zsh/zap/master/install.zsh) --branch release-v1 --keep
