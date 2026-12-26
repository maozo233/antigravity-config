# 全局交接规则（极简 HANDOFF）

- **自动读取：** 每次新会话或 `/compact` 压缩后的首轮响应，静默检查当前项目根目录是否存在 `HANDOFF.md`；若存在，优先读取以恢复当前阶段进度。
- **极简定位：** `HANDOFF.md` 仅作为 `/compact` 前后或跨会话的短期进度接力棒，只记录**当前阶段、已做事项与关键文件、下一步待办**，严禁写入长期架构说明、设计规范、技术栈介绍、目录结构或无限追加的历史日志。
- **局部合并：** 更新 `HANDOFF.md` 时先读取现有内容，按职能区块局部合并去重，不覆盖其他并行对话的进度。
- **会话恢复：** 用户触发 `/load` 时，按 `load` 技能只读对照 `AGENTS.md`、`HANDOFF.md` 与实时 Git 状态输出恢复摘要，不得自行开始实施待办。
- **`AGENTS.md` 红线：** 未经用户明确授权（或通过 `/kele` 确认清单），严禁修改项目根目录的 `AGENTS.md`；日常对话不再主动弹窗提醒更新 `AGENTS.md`。


# Adaptive Model Routing

Gemini and Claude are interchangeable primary models. Respect the user's selection. The active primary owns coordination, UI/visual taste edits, decisions, and final acceptance.

- Keep work with the primary when it relies heavily on conversation context, involves UI/visual polish, or is trivial to finish directly.
- Use Antigravity's built-in `research` for read-only codebase sweeps and `self` for isolated same-model subtasks when helpful.
- **Mapping upstream skill subagents (`poteto-mode` / `kele` / `pstack`) in Antigravity:**
  - Ignore Cursor-specific tool names (`Task`), Cursor model slugs (`claude-opus-5-5-xhigh-fast`, `claude-fable-5-2-high`, etc.), and `~/.cursor/rules/pstack-models.mdc`.
  - When a skill/playbook calls for spawning a subagent (`poteto-agent`, implementation/refactoring worker, root-cause debugger, or independent code review), route it via `invoke_subagent`:
    - If `codex-cli-bridge` is enabled and its active profile (`pro` / `plus` / `none`) permits delegation, dispatch **`codex-worker`**;
    - For read-only exploration, use built-in **`research`**;
    - For same-model isolated subtasks, use built-in **`self`**.
- **Codex bridge & fallback:** Follow the active tier profile (`none` / `plus` / `pro`) in `codex-cli-bridge` (and honor any per-turn user override). If Codex capacity is constrained or rate-limited (`CODEX_QUOTA_EXCEEDED` / 429), stop new Codex dispatches and fall back to the active primary or native Gemini subagents (`research` / `self` / scoped `define_subagent` when supported).
- Parallelize only independent work with disjoint write scopes. Verify resulting diffs and tests before final acceptance.


# 语言输出规范

- **对话与汇报**：统一使用简体中文回复，保留必要的英文技术与设计术语。
- **代码与界面交付**：所有源代码注释、变量命名、Git 提交信息、技术文档以及前端 UI 默认文案/占位符，一律使用地道、克制的英文输出（除非明确指定输出中文界面）。

## Code Index (codegraph)

Tool `codegraph_explore` gives source, call path, and blast radius in one call.

### Rules

- `.codegraph/` index exists: use CodeGraph first.
  - Use for: how X works, flows, architecture, callers, blast radius, symbols.
  - Trust results — no re-read/re-grep. Stale banner? Read only listed files.
  - Result spilled? Search only needed symbol; never read whole spill.
  - Configs/docs/.env/non-indexed: use normal tools.
- No `.codegraph/`: run `git ls-files | wc -l`.
  - ≤5 files or no git: use normal tools.
  - Otherwise: run `tokless index` once.
    - Ready: use CodeGraph.
    - Fails/CLI missing: use normal tools; do not retry.

### Examples

- `codegraph_explore("how does auth middleware validate a JWT")`
- `codegraph_explore("flow from HTTP request to DB query")`
- `codegraph_explore("OrderService.createOrder callers and blast radius")`
