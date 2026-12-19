# 全局交接与进度管理规则（HANDOFF）

- **自动读取：** 每次新会话的首轮响应，以及每次执行 `/compact` 压缩后的首轮响应，必须先静默检查当前项目根目录是否存在 `HANDOFF.md`；若存在，优先读取以恢复最新进度、设计规范与限制条件。
- **节点主动落盘：** 每当完成一个独立功能模块、修复关键 Bug 或结束一轮复杂排查时，无需等待指令，主动更新当前项目根目录下的 `HANDOFF.md`。
- **局部合并与隔离：** 更新 `HANDOFF.md` 时，必须先读取现有内容，按职能区块（如 `## Design`、`## Dev`、`## General`）自动归类并合并去重（用最新状态替换同事项旧描述），严禁全量覆盖抹除其他并行对话的进度，也严禁无限追加历史日志。未经明确授权，严禁修改 `AGENTS.md`（执行 `/save` 时仅可列出拟沉淀至 `AGENTS.md` 的内容，须经用户确认后方可写入）。
- **会话恢复：** 用户触发 `/load` 时，按 `load` 技能只读读取 `AGENTS.md` 与 `HANDOFF.md` 并对照 Git 实际状态输出恢复摘要，不得自行开始实施待办。
- **主动询问更新 `AGENTS.md`：** 保持“未经明确授权严禁直接修改 `AGENTS.md`”的红线不变；但当检测到以下任一条件时，在当前回复末尾使用**加粗字体**附加一句简短询问（例如：“**检测到 [具体变更]，是否需要将其沉淀更新至 `AGENTS.md`？**”）：
  1. 当前项目根目录缺少 `AGENTS.md`（仅在新会话首轮提醒一次）；
  2. 本轮对话确立了新的技术栈、目录结构、核心代码/设计规范，或新增了长期生效的硬性禁令（Negative Constraints）；
  3. 整理 `HANDOFF.md` 时，发现某项阶段性方案已彻底定型，适合移入静态规范。
- **低噪音约束：** 日常修 Bug、微调样式或未定型的探索性讨论，严禁触发此询问。


# Adaptive Model Routing

Gemini and Claude are interchangeable primary models. Respect the user's selection. The active primary owns coordination, decisions, and final acceptance. Keep work with the primary when it relies on conversation context, needs a consistent design or implementation, or is cheaper to finish directly.

- Assess each task using context size and dependency, input modalities, reasoning and tool needs, risk, and how clearly the work can be separated. Consider actual model availability, subscription capacity, latency, and handoff cost. Use Google AI Ultra 5× and the active ChatGPT subscription tier (configured in `codex-cli-bridge`) as capacity context. Route by task characteristics without fixed project mappings, file-count thresholds, or quota shares.
- Use inherited agents when separate planning or review adds value. Consider the actual implementer's model when selecting an independent reviewer. Gemini Pro (Neon) is available for context-heavy or multimodal read-only work and independent review, including from Claude sessions. Use Flash / Gemini Helium (`fast-runner`) for parallel bounded implementation, focused routine coding, builds, test runs, and log compression where it can meet the acceptance criteria cleanly. Invoke only agents with the tools and permissions the task requires.
- If the optional Codex bridge is enabled, follow its active subscription profile (`pro` or `plus` in `codex-cli-bridge`) when delegating work to `codex-worker`. If Codex capacity is constrained or rate-limited, route pending Codex work to Gemini. Choose Pro for work requiring advanced reasoning and Flash when bounded execution is sufficient. In a Claude session, keep Claude as coordinator. If write-capable Pro is required, use the current Gemini primary or define a scoped Pro subagent with `define_subagent` when supported. Keep `gemini-fallback` read-only. If no suitable Gemini executor is available, report the limitation and continue with the active primary within its permissions when possible.
- Parallelize only independent work with disjoint write scopes. Run dependent checks after changes land. Verify work on the resulting state before final acceptance. On failure, reassess the cause, inspect any partial changes, and pass only the required context when rerouting.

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
