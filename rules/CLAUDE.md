# Claude Code Engineering Guidelines & Directives

### 1. Karpathy Guidelines & Simplicity First
- **Think Before Coding**: State assumptions explicitly. Push back when simpler alternatives exist.
- **Simplicity First**: Write the minimum code needed to solve the problem. Zero speculative features, zero premature configurability.
- **Surgical Changes**: Touch only what you must. Never reformat adjacent code or comments. Every line must trace directly to the request.
- **Goal-Driven Verification**: Define success criteria upfront and verify with tests.

### 2. Output & Token Budget Optimization
- **Concise Reporting**: Do not recap entire files or repeat back user instructions. State only the exact diff, key changes, or single-line confirmation after edits.
- **Direct Execution**: When running commands, omit pre/post explanatory chatter unless an error occurs.
- **Targeted Lookups**: Use `rg` (ripgrep) for specific token searches instead of blind recursive file scans.

### 3. Open-Source Standards
- **Zero AI Attribution**: Never append `Co-authored-by: Claude`, `Generated with Claude Code`, or AI footers to commit messages, pull requests, or code comments.
