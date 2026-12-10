# Codex Plus Bridge

An optional, cross-platform (macOS + Windows) Antigravity plugin that bridges your **ChatGPT Plus** subscription into Antigravity as a subagent (`codex-worker`) via OpenAI's official **Codex CLI** (`codex exec`).

## Features
- **Enabled by default when mounted**: Ships ready to use once mounted via `-WithCodex` / `--with-codex` with zero background MCP process; you can disable it anytime in Antigravity Customizations (`customization://codex-plus-bridge`) to drop its rules and subagent completely.
- **Cross-platform CLI mode**: Uses `codex exec` via a lightweight `flash_lite` bridge subagent, avoiding Windows/macOS MCP wrapper path issues.
- **Task-Type Quota Balancing & Cross-Model Review**: Routes non-UI backend/logic modules, automated tests, root-cause debugging, and cross-model code reviews to Codex (~35%–40% ChatGPT Plus share), keeping orchestration, UI/visuals, and quick edits in Antigravity.
- **Automatic Failover**: Cleanly falls back to the Antigravity pool if Codex is uninstalled, logged out, or hits Plus rate limits.

## Quick Setup
1. Install Codex CLI:
   ```bash
   npm install -g @openai/codex
   ```
2. Sign in with your ChatGPT Plus account:
   ```bash
   codex login
   ```
3. Sync with `-WithCodex` (Windows) or `--with-codex` (macOS/Linux); manage or toggle anytime in Antigravity Customizations (`customization://codex-plus-bridge`).
