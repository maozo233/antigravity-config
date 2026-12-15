# Optional Codex Routing (ChatGPT Plus Profile)

When the bridge is enabled, consider `codex-worker` alongside the active primary and Gemini specialists under the routing rules in `GEMINI.md`. Delegate when the expected quality, time, or independence gains justify transferring context and consuming Plus capacity.

- Choose `gpt-6.2-sol` with `medium` reasoning for bounded work that needs moderate reasoning. Choose `gpt-6.3-astra` with `medium` reasoning when uncertainty, consequential tradeoffs, or iterative environment interaction justify it. Consider the actual input, required tools, and model availability for each task. Preserve the active primary's ownership of the overall result.
- Give each dispatch the model ID, reasoning effort (`medium`), access mode, workspace and file scope, minimum necessary context, and acceptance criteria. Check the returned status and verify the resulting diff and relevant tests before accepting changes.
- When a reliable quota signal indicates constrained Plus capacity, or the bridge reports `CODEX_QUOTA_EXCEEDED`, route pending GPT work to Gemini using `GEMINI.md`, even in a Claude session. Stop new Codex dispatches while the constraint persists. Treat an ambiguous 429 as a pool-level limit for the session unless recovery is confirmed.
- For missing CLI or authentication, use the native pool until the prerequisite is restored. If the requested model or effort is unavailable, reassess the remaining candidates explicitly. Never silently retry on an arbitrary default model or switch to API-key billing.
