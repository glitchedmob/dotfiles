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

Pi uses built-in MCP and codemode. Configure MCP servers separately on each
machine in `~/.pi/agent/mcp.json` and `~/.mcporter/mcporter.json`. Chezmoi
leaves both files alone.

Pi extensions follow the latest npm releases. When Pi is available, `chezmoi apply`
and `chezmoi apply ~/.pi` run `pi update --extensions` after writing settings.
Run that command directly to update extensions between applies.

To skip Claude Bridge and its models on one machine, set `disablePiClaude = true`
under `[data]` in `~/.config/chezmoi/chezmoi.toml`, then run
`chezmoi apply ~/.pi/agent/settings.json`.
