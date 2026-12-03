# Dotfiles

Keep my shell, Git, and development-tool configuration consistent across macOS
and Fedora.

Share dotfiles through chezmoi and keep platform-specific setup separate.

## Rust on macOS

`mac/install.sh` installs Rustup with the official installer. Chezmoi loads
Cargo's environment from `.zshenv`, so login shells and IDEs can find it.

If you already installed Rustup through Homebrew, run `brew uninstall rustup`
before running the macOS setup again. Keep `~/.rustup` and `~/.cargo` to reuse
your toolchains and Cargo data.

## Pi

Pi uses built-in MCP and codemode. The web access package is pinned in
`chezmoi/dot_pi/agent/settings.json`.
