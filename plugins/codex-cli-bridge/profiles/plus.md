# Optional Codex Routing (ChatGPT Plus Profile — Selective Delegation)

When the bridge is enabled under the **`plus`** profile, use `codex-worker` **selectively** alongside the active primary and Antigravity's native subagents (`research`, `self`). Delegate only when expected quality, speed, or cross-model independence clearly justifies consuming ChatGPT Plus quota.

- **Model & thinking level**:
  - Use **`gpt-6.3-astra` with `low` reasoning** for routine, bounded implementation or straightforward refactoring.
  - Use **`gpt-6.3-astra` with `medium` reasoning** for higher-uncertainty tasks, consequential tradeoffs, or independent cross-model reviews. Do **not** auto-escalate to `high` / `xhigh` unless explicitly requested by the user in the current turn.
- **Per-turn & persistent overrides**: Always honor an explicit per-turn user instruction (e.g., "这轮用 6.3 high", "这轮不用 codex"). If the user asks to switch tier permanently (`none` / `plus` / `pro`), copy `profiles/<tier>.md` into `~/.gemini/config/plugins/codex-cli-bridge/rules/AGENTS.md`.
- **Dispatch contract**: Give each dispatch the model ID, reasoning effort (`low` / `medium` / `high` / `xhigh`), access mode (`read-only` or `workspace-write`), workspace/file scope, minimum context, and acceptance criteria. Verify the resulting diff and tests before accepting.
- **Fallback**: On constrained Plus capacity or `CODEX_QUOTA_EXCEEDED` / 429, stop new Codex dispatches and route pending work to the active primary or native Gemini subagents (`GEMINI.md`). Never silently retry on an arbitrary default model or switch to API-key billing.
