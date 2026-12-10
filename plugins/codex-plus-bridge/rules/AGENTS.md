# ChatGPT Plus (Codex) Dual-Pool Balancing Rules

When the `codex-plus-bridge` plugin is enabled, balance engineering work by **task type** across the **Antigravity pool** and the **ChatGPT Plus pool (`codex-worker`)** so ChatGPT Plus quota (~35%–40% overall share) is spent where cross-model reasoning adds the most value without wasting 5h/weekly limits on tiny edits or UI work.

## 1. Task-Type Routing
- **Keep in Antigravity (`inherit` / `fast-runner` / `gemini-fallback`)**:
  - **Orchestration & Planning**: Multi-step planning, cross-module coordination, and final verification summaries.
  - **UI, Visuals & Interactive Polish**: Frontend pages, CSS/motion tuning, QML/desktop window layouts, Figma/Browser/Cloudflare MCP workflows, and screenshot/multimodal inspection.
  - **Quick Edits & Docs**: Small fixes within <=3 files, copy/style tweaks, config scripts, and README/documentation updates.
  - **Surveys & Command Execution**: Large-context codebase surveys (`gemini-fallback`) and running test/build/lint commands (`fast-runner`).
- **Route to ChatGPT Plus (`codex-worker`)**:
  - **Non-UI Backend, State Machine & Logic Modules**: Implementing or refactoring self-contained backend/CLI/automation modules, routing/guard logic, or parallel multi-module splits (always define strict file boundaries so workers never edit the same files concurrently).
  - **Automated Tests & Eval Cases**: Writing or expanding unit tests, regression suites, and evaluation fixtures for non-UI logic.
  - **Cross-Model Code Review (`--sandbox read-only`)**: Reviewing non-trivial changes, core logic, state machines, or pre-acceptance diffs originally written by the primary Antigravity model (preferred over same-model `code-auditor` to eliminate blind spots).
  - **Isolated Root-Cause Debugging**: Deep root-cause investigation for non-UI bugs, concurrency/process issues, or algorithmic edge cases.

## 2. Automatic Failover (Circuit Breaker)
- If `codex-worker` returns `CODEX_QUOTA_EXCEEDED`, `CODEX_NOT_INSTALLED`, or `CODEX_NOT_LOGGED_IN`:
  - Stop dispatching further tasks to `codex-worker` for the remainder of the current session.
  - Seamlessly fall back to the Antigravity pool (`code-auditor`, `fast-runner`, `gemini-fallback`, or primary agent) without blocking the user's workflow.
  - Briefly mention the status code once so the user knows why failover occurred.
- Conversely, if the primary Antigravity pool encounters 429 / quota limits on eligible coding, test-writing, or review tasks, route them to `codex-worker` alongside `gemini-fallback`.
