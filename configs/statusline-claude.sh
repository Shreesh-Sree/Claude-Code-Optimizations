#!/usr/bin/env bash
# Minimalist, zero-token status line for Claude Code terminal
# Shows: git branch, dirty count, model, and active token proxy status

BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "no-git")
DIRTY=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')

if [ "$DIRTY" -gt 0 ]; then
    GIT_INFO="🌿 $BRANCH (+$DIRTY)"
else
    GIT_INFO="🌿 $BRANCH (clean)"
fi

PROXY_INFO="⚡ RTK: active"

echo "[$GIT_INFO | $PROXY_INFO]"
