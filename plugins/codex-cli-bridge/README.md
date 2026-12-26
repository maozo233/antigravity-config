# Codex CLI Bridge

An optional, cross-platform (macOS + Windows) Antigravity plugin that bridges your **ChatGPT** account into Antigravity as a subagent (`codex-worker`) via OpenAI's official **Codex CLI** (`codex exec`).

## Features
- **Opt-in**: A fresh installation starts disabled. Enable it in Antigravity Customizations (`customization://codex-cli-bridge`). The bridge uses no background MCP process.
- **Cross-platform CLI mode**: Uses `codex exec` via a lightweight `flash` bridge subagent, avoiding Windows/macOS MCP wrapper path issues.
- **Adaptive routing**: Aggressively delegates most non-trivial engineering, refactoring, debugging, and cross-model review work to `codex-worker` (`pro` profile uses `gpt-6.3-astra` at `medium` for all standard tasks and `high` for tough/high-stakes work; `plus` profile uses `gpt-6.2-sol` and `gpt-6.3-astra` conservatively at `medium`).
- **Gemini fallback**: Pending GPT work returns to Gemini when Pro capacity is constrained or rate-limited. Availability of Sol and Astra depends on the signed-in account and CLI version.

## Subscription Profiles (`profiles/`)
Three routing profiles are bundled under `profiles/` (only the active one is installed into `rules/AGENTS.md` so they never conflict):
- **`pro`** *(default)*: Aggressive delegation to `codex-worker`; uses `gpt-6.3-astra` (`medium` for all standard tasks, escalating to `high` for tough bugs/audits/tradeoffs, with `low`/`xhigh` supported on explicit user instruction).
- **`plus`**: Selective delegation suited for ChatGPT Plus limits; uses `gpt-6.2-sol` (`medium`) for bounded work and `gpt-6.3-astra` (`medium`) for uncertain/complex work without auto-escalating to `high`.
- **`none`**: On-demand only; never delegates proactively—invokes `codex-worker` only when explicitly requested by the user in the current turn.

Switch profiles anytime (or override per turn directly in chat, e.g., `"这轮用 6.3 high"` / `"把 codex 切到 plus"`):
- Windows: `powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/sync.ps1 -WithCodex -CodexProfile pro` (or `plus` / `none`)
- macOS/Linux: `sh ./scripts/sync.sh --with-codex --codex-profile pro` (or `plus` / `none`)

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
