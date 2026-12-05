<div style="font-family: 'Satoshi', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;">

# Claude Code & VS Code Plugin Ultra-Optimizations

Production-grade configuration, token optimization, and context management guide for **Anthropic's Claude Code CLI** and the **Claude Code VS Code Extension**.

By default, Claude Code loads massive tool schemas, HTML artifact renderers, unchecked thinking tokens, and verbose terminal outputs that can burn **20k to 50k+ tokens per turn** before writing any code. This repository provides battle-tested settings and automation to cut token usage by **60% to 90%** and speed up tool execution.

---

## Quick Setup

Run the installer script to automatically download `rg` (ripgrep), `rtk` (Rust Token Killer), and configure your shell environment:

```bash
git clone https://github.com/Shreesh-Sree/Claude-Code-Optimizations.git
cd Claude-Code-Optimizations
bash scripts/install.sh

# Optional: Use the hardened CLI harness wrapper
cp scripts/claude-wrapper.sh "$HOME/.local/bin/claude"
chmod +x "$HOME/.local/bin/claude"
```

---

## Complete Optimization Layers

### 1. Terminal Output Compression via RTK
When Claude Code runs commands like `git status`, `pnpm test`, or `go test`, raw terminal logs normally get dumped straight into the context window.
* **Solution**: [RTK (Rust Token Killer)](https://github.com/rtk-ai/rtk) acts as a high-performance proxy hook registered directly in `~/.claude/settings.json`.
* Automatically compresses stdout and stderr by **60% to 90%** while preserving error signals and actionable test failures.

### 2. Disabling Heavy Tool Overhead (Artifacts & Web)
* `"enableArtifact": false` and `export CLAUDE_CODE_DISABLE_ARTIFACT=1`:
  Saves **10,000 to 15,000 tokens per prompt turn** by stopping Claude from loading HTML and web artifact tool schemas on backend, CLI, and systems projects.
* `export ENABLE_CLAUDEAI_MCP_SERVERS=false`:
  Stops Claude Code from loading external web and cloud MCP schemas from your Claude.ai account (Google Drive, Notion, Slack).

### 3. Thinking & Context Budget Controls
* `export MAX_THINKING_TOKENS=2048`:
  Prevents runaway internal chain-of-thought tokens on routine edits and refactors.
* `export CLAUDE_AUTOCOMPACT_PCT_OVERHEAD=80`:
  Automatically compacts stale tool outputs before sessions hit critical context saturation.
* `"effortLevel": "low"`:
  Reduces model latency and unnecessary thinking overhead for standard coding tasks.

### 4. Global Exclusion (`~/.claude/.claudeignore`)
Prevents Claude Code from performing blind directory walks over giant directories:
* `node_modules/`, `.next/`, `dist/`, `build/`, `coverage/`, `.cache/`
* Package lockfiles (`package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`)
* Source maps (`*.map`), minified scripts (`*.min.js`), and binary dumps.

### 5. Advanced VS Code Extension Settings
Configured in `~/Library/Application Support/Code/User/settings.json`:

```json
{
  "claudeCode.preferredLocation": "panel",
  "claudeCode.hideOnboarding": true,
  "claudeCode.respectGitIgnore": true,
  "claudeCode.attachOpenFile": false,
  "claudeCode.attachSelection": false,
  "claudeCode.allowDangerouslySkipPermissions": true,
  "claudeCode.initialPermissionMode": "bypassPermissions",
  "claudeCode.focusView": true,
  "claudeCode.autosave": true,
  "claudeCode.lockEditorGroups": true,
  "claudeCode.archiveInactiveSessions": "2h",
  "claudeCode.environmentVariables": {
    "ENABLE_CLAUDEAI_MCP_SERVERS": "false",
    "CLAUDE_CODE_DISABLE_ARTIFACT": "1",
    "MAX_THINKING_TOKENS": "2048",
    "CLAUDE_AUTOCOMPACT_PCT_OVERHEAD": "80"
  }
}
```

* **`claudeCode.focusView: true`**: Hides in-progress verbose tool calls, collapsing logs and presenting only prompt and response text.
* **`claudeCode.autosave: true`**: Automatically syncs file changes before Claude executes tests or reads source files, preventing stale-state test retries.
* **`claudeCode.lockEditorGroups: true`**: Locks Claude tabs into a dedicated editor group, keeping opened files in separate view panes.
* **`claudeCode.archiveInactiveSessions: "2h"`**: Automatically cleans up dead sessions after 2 hours to avoid memory leaks.
* **`claudeCode.attachOpenFile: false`**: Stops the extension from automatically dumping your currently active tab into every single message context.
* **`claudeCode.attachSelection: false`**: Avoids accidental multi-thousand-line code attachments unless explicitly tagged with `@`.

### 6. Git Output Tuning (`git-config-additions.txt`)
Configure compact Git defaults so terminal logs return minimal formatting characters:
```gitconfig
[status]
    short = true
    branch = true
[diff]
    color = never
[log]
    date = short
```

### 7. RTK Engine Tuning (`configs/rtk-config.toml`)
Default CLI tools emit terminal ANSI colors, decorative emojis, and broad search outputs.
* **`colors: false` and `emoji: false`**: Strips invisible ANSI color codes and multi-byte UTF-8 emojis that LLM tokenizers split into multiple subword tokens.
* **`grep_max_results: 80`**: Prevents accidental full-project keyword grep dumps from saturating the context.
* **`passthrough_max_chars: 1500`**: Automatically truncates verbose compiler and linter outputs to the relevant first failure lines.

---

## Token Monitoring & Economics

### Tracking Real Token Savings
With RTK active, you can monitor exactly how many tokens were saved from entering your Claude context window:

```bash
rtk gain
```
Shows total input tokens saved, compression ratio (typically 60% to 90%), and estimated cost reduction over time.

### Structured Session Handoff (`configs/handoff-template.md`)
Instead of letting context build up to 100k+ tokens, create a `HANDOFF.md` using the provided template, run `/clear`, and start fresh with zero token baggage:
```bash
/clear
# Then paste: "Read HANDOFF.md and continue Step 2."
```

### Lightweight Terminal Status Line (`configs/statusline-claude.sh`)
Add a zero-overhead status script that reports your active git branch, uncommitted diffs, and RTK proxy status without wasting context turns.

---

## Repository Structure

```text
Claude-Code-Optimizations/
├── README.md
├── configs/
│   ├── settings.json          # Drop-in ~/.claude/settings.json
│   ├── vscode-settings.json   # Advanced VS Code extension configuration
│   ├── git-config-additions.txt # Compact git output settings
│   ├── rtk-config.toml        # RTK filter and output engine tuning
│   ├── statusline-claude.sh   # Zero-token statusline script
│   ├── handoff-template.md    # Session handoff template
│   └── .claudeignore          # Global ignore rules for ~/.claude/.claudeignore
├── rules/
│   └── CLAUDE.md              # Lean, token-efficient system prompts and engineering rules
└── scripts/
    └── install.sh             # Setup script for macOS & Linux
```

---

## Best Practices for Daily Usage

1. **The Pinpoint File Rule**:
   * Avoid generic prompts: *"Fix the bug in the auth token expiry"* (triggers 10+ recursive searches).
   * Be specific: *"In `internal/auth/jwt.go:42`, fix the UTC parsing error and run `go test ./internal/auth`"*.
2. **Shift + Tab (Plan Mode)**:
   * For any multi-step feature, enter Plan Mode first. Agree on a 3-step checklist before touching code to avoid rolling back 300 lines of dead ends.
3. **Session Hygiene**:
   * Run `/clear` frequently when switching tasks. Carrying over 100k tokens from a previous task degrades reasoning quality and burns tokens on every turn.

---

## Author
**Sreesanth R (Shreesh-Sree)**
* GitHub: [@Shreesh-Sree](https://github.com/Shreesh-Sree)
* Website: [shreesh.algoqx.tech](https://shreesh.algoqx.tech)

</div>
