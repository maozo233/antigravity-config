# ChatGPT Plus (Codex) Dual-Pool Balancing Rules

When the `codex-plus-bridge` plugin is enabled, balance engineering work by **task type** across the **Antigravity pool** and the **ChatGPT Plus pool (`codex-worker`)** so ChatGPT Plus quota (~35%–40% overall share) is spent where cross-model reasoning adds the most value without wasting 5h/weekly limits on tiny edits or UI work.

## 0. Precedence
- While this plugin is enabled, its routing overrides the generic split in the global `GEMINI.md` for the task types listed under "Route to ChatGPT Plus" below.
- If the plugin is disabled or the circuit breaker (Section 3) has tripped, fall back to the Antigravity-only split defined in `GEMINI.md`.

## 1. Task-Type Routing
- **Keep in Antigravity (`inherit` / `fast-runner` / `gemini-fallback`)**:
  - **Orchestration & Planning**: Multi-step planning, cross-module coordination, and final verification summaries.
  - **UI, Visuals & Interactive Polish (primary agent only)**: Frontend pages, component structure, CSS/motion tuning, QML/desktop window layouts, Figma/Browser/Cloudflare MCP workflows, screenshot/multimodal inspection, and UI-related tests (component, E2E, visual regression). Never split these across workers, even when they span multiple files.
  - **Quick Edits & Docs**: Small fixes within <=3 files, copy/style tweaks, config scripts, and README/documentation updates.
  - **Surveys & Command Execution**: Large-context codebase surveys (primary agent or `gemini-fallback`) and running test/build/lint commands (`fast-runner`).
  - **Mechanical Changes**: Clearly specified, low-risk batch edits (renames, token replacement, boilerplate) go to `fast-runner`.
- **Route to ChatGPT Plus (`codex-worker`)**:
  - **Non-UI Backend, State Machine & Logic Modules**: Implementing or refactoring self-contained backend/CLI/automation modules, routing/guard logic, or parallel multi-module splits (always define strict file boundaries so workers never edit the same files concurrently).
  - **Complex Steps from `core-architect` Plans**: Non-trivial logic steps produced by `core-architect`; mechanical steps still go to `fast-runner`.
  - **Writing Automated Tests & Eval Cases**: Writing or expanding unit tests, regression suites, and evaluation fixtures for non-UI logic. Running them stays with `fast-runner`.
  - **Cross-Model Code Review (`--sandbox read-only`)**: Reviewing non-trivial changes, core logic, state machines, or pre-acceptance diffs originally written by the primary Antigravity model (preferred over same-model `code-auditor` to eliminate blind spots).
  - **Isolated Root-Cause Debugging**: Deep root-cause investigation for non-UI bugs, concurrency/process issues, or algorithmic edge cases.

## 2. Verification Loop
- After `codex-worker` returns `STATUS: PASS (via codex exec)` for an implementation task, run the relevant tests/build via `fast-runner`, then have the primary agent review the diff before treating the task as done.
- Never accept a `codex-worker` result that does not report `via codex exec`.

## 3. Automatic Failover (Circuit Breaker)
- If `codex-worker` returns `CODEX_QUOTA_EXCEEDED`, `CODEX_NOT_INSTALLED`, or `CODEX_NOT_LOGGED_IN`:
  - Stop dispatching further tasks to `codex-worker` for the remainder of the current session.
  - Fall back to the Gemini side of the Antigravity pool without blocking the user's workflow:
    - **Implementation & test writing**: the primary agent handles it directly.
    - **Review & root-cause debugging**: `gemini-fallback` (cross-model when the primary is Claude, independent-context review when the primary is Gemini); `code-auditor` only as a last resort.
  - Briefly mention the status code once so the user knows why failover occurred.
- If the primary agent is **Claude** and hits 429 / quota limits on eligible coding, test-writing, or review tasks, route them to `codex-worker` or `gemini-fallback`.
