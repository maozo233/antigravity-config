# Optional Codex Routing (None Profile — On-Demand Only)

When the bridge is enabled under the **`none`** profile, **do NOT proactively delegate** tasks to `codex-worker`. Keep all planning, implementation, debugging, and reviews on the active primary and Antigravity's native subagents (`research`, `self`).

- **Explicit user override only**: Invoke `codex-worker` **only** when the user explicitly requests Codex / `codex-worker` / GPT-6.3 in the current turn (e.g., "用 codex 审一下" or "派 codex 6.3 high 查一下").
- **Default model & thinking level when explicitly invoked**: Use `gpt-6.3-astra` with `medium` reasoning unless the user specifies another allowed model (`gpt-6.2-sol`) or reasoning effort (`low`, `medium`, `high`, `xhigh`).
- **Dynamic switching**: If the user asks to switch Codex tier permanently (e.g., "把 codex 切到 plus/pro"), copy the matching file from `plugins/codex-cli-bridge/profiles/<tier>.md` into `~/.gemini/config/plugins/codex-cli-bridge/rules/AGENTS.md` and report the change.
- **Fallback**: On missing CLI, missing login, or `CODEX_QUOTA_EXCEEDED` / 429, report the status and complete the task on the native pool without switching to API-key billing.
