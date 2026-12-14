#!/bin/bash

if [ -z "${BASH_VERSION:-}" ] || [ "${BASH_VERSINFO:-0}" -lt 4 ]; then
    for candidate_bash in /opt/homebrew/bin/bash /usr/local/bin/bash; do
        if [ -x "$candidate_bash" ]; then
            exec "$candidate_bash" "$0" "$@"
        fi
    done
    echo "ERROR: dev-tools.sh requires Homebrew bash (4+). Install with: brew install bash"
    exit 1
fi

set -e

echo "=== Dev Tools Setup ==="

echo ""
echo "--- Rustup ---"
if [ -x "${CARGO_HOME:-$HOME/.cargo}/bin/rustup" ]; then
    echo "✓ Rustup already installed"
else
    echo "Installing Rustup..."
    (
        set -o pipefail
        curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs |
            sh -s -- -y --no-modify-path
    )
fi

echo ""
echo "--- nvm ---"
if [ ! -d "$HOME/.nvm" ]; then
    echo "Installing nvm..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh | PROFILE=/dev/null bash
else
    echo "✓ nvm already installed"
fi

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

echo ""
echo "--- Node.js ---"
if command -v nvm &>/dev/null; then
    echo "Installing latest Node LTS..."
    nvm install --lts
    nvm alias default node
else
    echo "nvm not found, skipping Node install"
fi

echo ""
echo "--- pnpm ---"
export PNPM_HOME="$HOME/.local/share/pnpm"
export PATH="$PNPM_HOME/bin:$PATH"
if command -v pnpm &>/dev/null; then
    echo "✓ pnpm already installed"
else
    echo "Installing pnpm..."
    curl -fsSL https://get.pnpm.io/install.sh | PNPM_NO_MODIFY_PATH=1 sh -
fi

echo ""
echo "--- Pi ---"
if command -v npm &>/dev/null; then
    echo "Installing Pi..."
    npm install -g --ignore-scripts @earendil-works/pi-coding-agent
else
    echo "npm not found, skipping Pi install"
fi

echo ""
echo "--- Python ---"
if command -v pyenv &>/dev/null; then
    echo "Installing latest Python..."
    pyenv install 3 --skip-existing
    pyenv global 3
else
    echo "pyenv not found, skipping Python install"
fi

echo ""
echo "--- Ruby ---"
if command -v rbenv &>/dev/null; then
    eval "$(rbenv init -)"
    RUBY_LATEST=$(rbenv install -l 2>/dev/null | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -1)
    if [ -n "$RUBY_LATEST" ]; then
        if [ -d "$HOME/.rbenv/versions/$RUBY_LATEST" ]; then
            echo "✓ Ruby $RUBY_LATEST already installed"
        else
            echo "Installing Ruby $RUBY_LATEST..."
            rbenv install "$RUBY_LATEST"
        fi
        rbenv global "$RUBY_LATEST"
    else
        echo "Could not determine latest Ruby version, skipping"
    fi
else
    echo "rbenv not found, skipping Ruby install"
fi

echo ""
echo "--- CocoaPods ---"
if command -v pod &>/dev/null; then
    echo "✓ CocoaPods already installed"
elif command -v gem &>/dev/null; then
    echo "Installing CocoaPods..."
    gem install cocoapods --no-document
else
    echo "gem not found, skipping CocoaPods install"
fi

echo ""
echo "--- tenv (Terraform/OpenTofu/Terragrunt) ---"
if command -v tenv &>/dev/null; then
    if tofu version &>/dev/null; then
        echo "✓ OpenTofu already installed"
    else
        echo "Installing latest OpenTofu..."
        tenv tofu install latest
        tenv tofu use latest
    fi
    
    if terraform version &>/dev/null; then
        echo "✓ Terraform already installed"
    else
        echo "Installing latest Terraform..."
        tenv terraform install latest
        tenv terraform use latest
    fi

    if terragrunt --version &>/dev/null; then
        echo "✓ Terragrunt already installed"
    else
        echo "Installing latest Terragrunt..."
        tenv terragrunt install latest
        tenv terragrunt use latest
    fi
else
    echo "tenv not found, skipping Terraform/OpenTofu/Terragrunt install"
fi

echo ""
echo "--- SDKMAN ---"
SDKMAN_BASH="/opt/homebrew/bin/bash"
if [ ! -f "$SDKMAN_BASH" ]; then
    SDKMAN_BASH="/usr/local/bin/bash"
fi

if [ ! -d "$HOME/.sdkman" ]; then
    echo "Installing SDKMAN..."
    "$SDKMAN_BASH" -c "curl -s 'https://get.sdkman.io' | $SDKMAN_BASH"
else
    echo "✓ SDKMAN already installed"
fi

source "$HOME/.sdkman/bin/sdkman-init.sh"

echo ""
echo "--- Java (JDK) ---"
if java -version &>/dev/null; then
    echo "✓ Java already installed: $(java -version 2>&1 | head -1)"
else
    echo "Installing latest JDK..."
    sdk install java
fi

echo ""
echo "--- .NET ---"
export PATH="/usr/local/share/dotnet:$PATH"

dotnet_sdk_installed() {
    dotnet --list-sdks 2>/dev/null | grep -q '^[0-9]'
}

if dotnet_sdk_installed; then
    echo "✓ .NET SDK already installed"
else
    ARCH=$(uname -m)
    if [ "$ARCH" = "arm64" ]; then
        DOTNET_ARCH="arm64"
    elif [ "$ARCH" = "x86_64" ]; then
        DOTNET_ARCH="x64"
    else
        echo "Unknown architecture: $ARCH, skipping .NET install"
        exit 0
    fi

    DOTNET_VERSION=$(curl -fsSL "https://dotnetcli.blob.core.windows.net/dotnet/release-metadata/releases-index.json" | python3 -c '
import json, sys
versions = [
    release["latest-sdk"]
    for release in json.load(sys.stdin)["releases-index"]
    if release.get("support-phase") in ("active", "maintenance")
    and "-" not in release["latest-sdk"]
]
print(max(versions, key=lambda version: tuple(map(int, version.split(".")))))
')
    DOTNET_PKG="dotnet-sdk-${DOTNET_VERSION}-osx-${DOTNET_ARCH}.pkg"
    DOTNET_URL="https://builds.dotnet.microsoft.com/dotnet/Sdk/${DOTNET_VERSION}/${DOTNET_PKG}"

    echo "Downloading latest stable .NET SDK ${DOTNET_VERSION} (${DOTNET_ARCH})..."
    curl -fsSL -o "/tmp/${DOTNET_PKG}" "${DOTNET_URL}"

    echo "Installing .NET SDK (requires sudo)..."
    sudo installer -pkg "/tmp/${DOTNET_PKG}" -target /

    rm "/tmp/${DOTNET_PKG}"

    if ! dotnet_sdk_installed; then
        echo "ERROR: no .NET SDK was found after installation" >&2
        exit 1
    fi

    echo "✓ .NET SDK installed"
fi

echo ""
echo "=== Dev Tools Setup complete ==="
