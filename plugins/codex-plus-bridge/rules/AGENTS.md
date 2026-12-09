# ChatGPT Plus (Codex) Dual-Pool Balancing Rules

When the `codex-plus-bridge` plugin is enabled, balance high-effort engineering work across both the **Antigravity pool** and the **ChatGPT Plus pool (`codex-worker`)** to keep quota consumption roughly 1:1 and improve code quality via cross-model review.

## 1. Task Routing & 1:1 Quota Balancing
- **Keep in Antigravity (`inherit` / `fast-runner` / `gemini-fallback`)**:
  - Main orchestration, architecture planning, and multi-file coordination.
  - UI/visual design work, Figma/Browser/Cloudflare MCP toolchains, and multimodal inspection.
  - Large-context codebase surveys (`gemini-fallback`) and fast test/build runs (`fast-runner`).
- **Offload to ChatGPT Plus (`codex-worker`)**:
  - **Parallel heavy modules (1:1 split)**: When implementing 2+ substantial independent modules or complex refactors, split them roughly 1:1 between Antigravity and `codex-worker` (always provide strict file boundaries so workers never edit the same files concurrently).
  - **Cross-model Code Review**: For non-trivial logic, concurrency, or pre-release audits originally written by the primary Antigravity model, prefer dispatching `codex-worker` in `--sandbox read-only` mode instead of same-model `code-auditor` to eliminate blind spots and save primary pool quota.
  - **Isolated algorithmic / backend debugging**: Delegate self-contained root-cause investigations or algorithm implementations to `codex-worker`.

## 2. Automatic Failover (Circuit Breaker)
- If `codex-worker` returns `CODEX_QUOTA_EXCEEDED`, `CODEX_NOT_INSTALLED`, or `CODEX_NOT_LOGGED_IN`:
  - Stop dispatching further tasks to `codex-worker` for the remainder of the current session.
  - Seamlessly fall back to the Antigravity pool (`code-auditor`, `fast-runner`, `gemini-fallback`, or primary agent) without blocking the user's workflow.
  - Briefly mention the status code once so the user knows why failover occurred.
- Conversely, if the primary Antigravity pool encounters 429 / quota limits on heavy coding or review, route eligible tasks to `codex-worker` alongside `gemini-fallback`.
