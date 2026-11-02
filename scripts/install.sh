#!/usr/bin/env bash
set -euo pipefail

echo "=========================================="
echo "⚡ Claude Code Ultra-Optimization Installer"
echo "=========================================="

# 1. Install ripgrep if missing
if ! command -v rg >/dev/null 2>&1; then
    echo "📦 Installing ripgrep (rg)..."
    mkdir -p "$HOME/.local/bin"
    TEMP_DIR=$(mktemp -d)
    ARCH=$(uname -m)
    OS=$(uname -s | tr '[:upper:]' '[:lower:]')
    
    if [ "$OS" = "darwin" ]; then
        if [ "$ARCH" = "arm64" ]; then
            RG_ASSET="ripgrep-14.1.1-aarch64-apple-darwin.tar.gz"
        else
            RG_ASSET="ripgrep-14.1.1-x86_64-apple-darwin.tar.gz"
        fi
        curl -fsSL "https://github.com/BurntSushi/ripgrep/releases/download/14.1.1/${RG_ASSET}" -o "${TEMP_DIR}/rg.tar.gz"
        tar -xzf "${TEMP_DIR}/rg.tar.gz" -C "${TEMP_DIR}"
        cp "${TEMP_DIR}"/ripgrep-*/rg "$HOME/.local/bin/rg"
        chmod +x "$HOME/.local/bin/rg"
    fi
    rm -rf "$TEMP_DIR"
    echo "✅ ripgrep installed to $HOME/.local/bin/rg"
else
    echo "✅ ripgrep is already installed"
fi

# 2. Install RTK (Rust Token Killer)
if ! command -v rtk >/dev/null 2>&1; then
    echo "📦 Installing RTK (Rust Token Killer)..."
    mkdir -p "$HOME/.local/bin"
    TEMP_DIR=$(mktemp -d)
    ARCH=$(uname -m)
    OS=$(uname -s | tr '[:upper:]' '[:lower:]')
    
    if [ "$OS" = "darwin" ]; then
        if [ "$ARCH" = "arm64" ]; then
            RTK_ASSET="rtk-aarch64-apple-darwin.tar.gz"
        else
            RTK_ASSET="rtk-x86_64-apple-darwin.tar.gz"
        fi
        curl -fsSL "https://github.com/rtk-ai/rtk/releases/download/v1.1.0/${RTK_ASSET}" -o "${TEMP_DIR}/rtk.tar.gz"
        tar -xzf "${TEMP_DIR}/rtk.tar.gz" -C "${TEMP_DIR}"
        cp "${TEMP_DIR}/rtk" "$HOME/.local/bin/rtk"
        chmod +x "$HOME/.local/bin/rtk"
    fi
    rm -rf "$TEMP_DIR"
    echo "✅ RTK installed to $HOME/.local/bin/rtk"
else
    echo "✅ RTK is already installed"
fi

# 3. Setup Shell Environment Variables
SHELL_RC="$HOME/.zshrc"
[ -f "$HOME/.bashrc" ] && [ ! -f "$HOME/.zshrc" ] && SHELL_RC="$HOME/.bashrc"

echo "⚙️ Adding environment variables to ${SHELL_RC}..."
if ! grep -q "CLAUDE_CODE_DISABLE_ARTIFACT" "$SHELL_RC"; then
    cat << 'ENV_EOF' >> "$SHELL_RC"

# Claude Code Optimizations
export ENABLE_CLAUDEAI_MCP_SERVERS=false
export CLAUDE_CODE_DISABLE_ARTIFACT=1
export MAX_THINKING_TOKENS=2048
export CLAUDE_AUTOCOMPACT_PCT_OVERHEAD=80
export PATH="$HOME/.local/bin:$PATH"
ENV_EOF
    echo "✅ Shell optimizations added"
else
    echo "ℹ️ Shell optimizations already exist in ${SHELL_RC}"
fi

# 4. Global .claudeignore
mkdir -p "$HOME/.claude"
if [ ! -f "$HOME/.claude/.claudeignore" ]; then
    cp "$(dirname "$0")/../configs/.claudeignore" "$HOME/.claude/.claudeignore"
    echo "✅ Installed global ~/.claude/.claudeignore"
fi

echo ""
echo "🚀 Setup completed! Restart your terminal or run: source ${SHELL_RC}"
