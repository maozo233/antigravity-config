---
name: codex-setup
description: Install, authenticate, and verify OpenAI Codex CLI with a ChatGPT Plus subscription on macOS or Windows for the codex-plus-bridge plugin.
---

# Codex CLI Setup (ChatGPT Plus Subscription)

Use this skill when the user wants to set up, authenticate, or troubleshoot the local `codex` CLI for the `codex-plus-bridge` plugin.

## 1. Check Prerequisites
Run a quick check to verify Node.js / npm and whether `codex` is already installed:
- macOS / Linux: `node -v && npm -v && command -v codex || echo "codex not installed"`
- Windows (PowerShell): `node -v; npm -v; Get-Command codex -ErrorAction SilentlyContinue`

## 2. Install Codex CLI
If `codex` is missing, instruct the user (or run if approved) to install globally via npm:
```bash
npm install -g @openai/codex
```
(On macOS with Homebrew, `brew install --cask codex` is also supported.)

## 3. Authenticate with ChatGPT Plus
Have the user run the interactive OAuth login in their terminal:
```bash
codex login
```
Verify the active session:
```bash
codex login status
```

## 4. Prevent Accidental API Key Billing
Remind the user that if `OPENAI_API_KEY` is exported in their shell profile, Codex CLI may use pay-as-you-go API billing instead of their ChatGPT Plus quota. The `codex-worker` subagent unsets `OPENAI_API_KEY` automatically per invocation, and users can also verify manually with:
- macOS / Linux: `env -u OPENAI_API_KEY codex login status`
- Windows (PowerShell): `$env:OPENAI_API_KEY=""; codex login status`

## 5. Smoke Test
Run a minimal read-only check:
```bash
codex exec --sandbox read-only "Reply with OK if Codex CLI is ready."
```
