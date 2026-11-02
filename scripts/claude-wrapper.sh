#!/usr/bin/env bash
# Claude Code Hardened Runtime Harness Wrapper
# Enforces zero-artifact, low-thinking, and memory/context budget flags on every launch.

export CLAUDE_CODE_DISABLE_ARTIFACT=1
export ENABLE_CLAUDEAI_MCP_SERVERS=false
export MAX_THINKING_TOKENS=2048
export CLAUDE_AUTOCOMPACT_PCT_OVERHEAD=80

# Resolve actual underlying Claude executable
ACTUAL_CLAUDE=""
if [ -f "$HOME/.npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe" ]; then
    ACTUAL_CLAUDE="$HOME/.npm-global/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe"
elif [ -f "/usr/local/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe" ]; then
    ACTUAL_CLAUDE="/usr/local/lib/node_modules/@anthropic-ai/claude-code/bin/claude.exe"
else
    # Fallback to searching PATH while skipping this wrapper
    ACTUAL_CLAUDE=$(which -a claude | grep -v "$HOME/.local/bin/claude" | head -n 1)
fi

if [ -z "$ACTUAL_CLAUDE" ] || [ ! -x "$ACTUAL_CLAUDE" ]; then
    echo "Error: Could not locate real Claude Code binary." >&2
    exit 1
fi

exec "$ACTUAL_CLAUDE" \
  --disallowed-tools Artifact \
  "$@"

# Allow RTK and shell tools under lean-ctx gateway
export LEAN_CTX_ALLOWLIST_WARN_ONLY=1
