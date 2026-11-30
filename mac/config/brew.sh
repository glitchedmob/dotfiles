#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "=== Installing Homebrew packages ==="

echo "Trusting taps declared in the Brewfile..."
while IFS= read -r tap; do
    brew trust --tap "$tap"
done < <(awk -F '"' '/^[[:space:]]*tap[[:space:]]+"/ { print $2 }' "$SCRIPT_DIR/Brewfile")

brew bundle --file="$SCRIPT_DIR/Brewfile"

echo "✓ Homebrew packages installed"
