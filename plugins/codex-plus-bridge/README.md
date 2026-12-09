# Codex Plus Bridge

An optional, cross-platform (macOS + Windows) Antigravity plugin that bridges your **ChatGPT Plus** subscription into Antigravity as a subagent (`codex-worker`) via OpenAI's official **Codex CLI** (`codex exec`).

## Features
- **Zero-cost idle state**: Ships with `"disabled": true` in `plugin.json` — no background MCP process, no injected rules, and no context overhead until explicitly enabled.
- **Cross-platform CLI mode**: Uses `codex exec` via a lightweight `flash_lite` bridge subagent, avoiding Windows/macOS MCP wrapper path issues.
- **1:1 Quota Balancing & Cross-Model Review**: When enabled, injects dual-pool scheduling rules to split heavy coding ~1:1 between Antigravity and ChatGPT Plus, and routes code reviews to Codex for heterogeneous cross-checking.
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
3. Enable **Codex Plus Bridge** in Antigravity Customizations (`customization://codex-plus-bridge`).
