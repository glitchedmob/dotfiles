#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")/.." && pwd)"
export PATH="$HOME/.local/bin:$PATH"

export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
if [ -s "$NVM_DIR/nvm.sh" ]; then
  source "$NVM_DIR/nvm.sh"
fi

npm install --global --prefix "$HOME/.local" --ignore-scripts @earendil-works/pi-coding-agent

export PNPM_HOME="$HOME/.local/share/pnpm"
export PATH="$PNPM_HOME/bin:$PATH"
if ! command -v pnpm >/dev/null 2>&1; then
  curl -fsSL https://get.pnpm.io/install.sh | PNPM_NO_MODIFY_PATH=1 sh -
fi

if ! command -v chezmoi >/dev/null 2>&1; then
  curl -fsSL https://get.chezmoi.io | sh -s -- -b "$HOME/.local/bin"
fi

chezmoi --source "$DOTFILES_DIR" apply
