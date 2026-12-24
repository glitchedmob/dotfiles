#!/bin/sh
set -eu

if command -v pi >/dev/null 2>&1; then
    cd "$HOME"
    pi update --extensions
fi
