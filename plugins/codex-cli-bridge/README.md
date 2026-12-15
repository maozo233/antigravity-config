# Codex CLI Bridge

An optional, cross-platform (macOS + Windows) Antigravity plugin that bridges your **ChatGPT** account into Antigravity as a subagent (`codex-worker`) via OpenAI's official **Codex CLI** (`codex exec`).

## Features
- **Opt-in**: A fresh installation starts disabled. Enable it in Antigravity Customizations (`customization://codex-cli-bridge`). The bridge uses no background MCP process.
- **Cross-platform CLI mode**: Uses `codex exec` via a lightweight `flash` bridge subagent, avoiding Windows/macOS MCP wrapper path issues.
- **Adaptive routing**: The selected Gemini or Claude primary actively delegates substantial engineering, debugging, and cross-model review work to Sol and Astra (`medium` by default, `high` when justified) backed by ChatGPT Pro alongside native agents.
- **Gemini fallback**: Pending GPT work returns to Gemini when Pro capacity is constrained or rate-limited. Availability of Sol and Astra depends on the signed-in account and CLI version.

## Quick Setup
1. Install Codex CLI:
   ```bash
   npm install -g @openai/codex
   ```
2. Sign in with your ChatGPT account:
   ```bash
   codex login
   ```
3. Sync with `-WithCodex` (Windows) or `--with-codex` (macOS/Linux); manage or toggle anytime in Antigravity Customizations (`customization://codex-cli-bridge`).
