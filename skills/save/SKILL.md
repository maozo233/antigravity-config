---
name: save
description: >-
  通过 /save 将当前会话的进展、决策与待办按职能区块局部合并更新至项目根目录的 HANDOFF.md，并按需将已定型的长期规范同步沉淀至 AGENTS.md。
  Use when the user triggers /save or asks to persist session progress before ending or switching conversations.
  Don't use for writing unrelated documentation.
---

# Save — 合并更新 HANDOFF.md，按需沉淀 AGENTS.md

当用户触发 `/save` 时，按以下流程执行。**用户触发 `/save` 即视为授权本次按需更新 `AGENTS.md`**，但仅限于下文第 2 部分定义的“已定型内容”。

## 0. 定位项目根目录
- 优先使用 `git rev-parse --show-toplevel`；非 Git 项目则使用当前活动工作区根目录。
- `HANDOFF.md` 与 `AGENTS.md` 均位于该根目录。

## 1. 更新 HANDOFF.md（每次必做）

1. **前置读取**：若 `HANDOFF.md` 存在则完整读取；不存在则创建。
2. **自动归类**：按内容属性归入职能区块，默认 `## Design`、`## Dev`、`## General`；若现有文件已有其他模块/职能标题则沿用，无需询问用户。
3. **合并与去重**：
   - 同一功能、模块或问题的最新进展直接替换旧描述，禁止无限追加历史日志。
   - 已完成的待办从 `下一步待办` 移除，并转入 `已完成进度与关键文件`。
   - 当前会话未涉及的区块原封不动保留，严禁全量覆盖抹除其他并行对话的进度。
4. **固定区块结构**（每个区块仅保留以下三项）：

```markdown
## <区块名>

### 已完成进度与关键文件
- ...

### 已确立的决策与限制条件
- ...

### 下一步待办
- ...
```

## 2. 按需更新 AGENTS.md（满足条件才做）

**仅当**本次会话出现以下任一“已定型、长期生效”的内容时才写入 `AGENTS.md`：
- 新确立或变更的技术栈、依赖选型、目录结构；
- 核心代码规范、设计规范（设计 token、组件约定、命名约定等）；
- 长期生效的硬性禁令（Negative Constraints）；
- `HANDOFF.md` 中某项阶段性方案已彻底定型，适合从“决策”移入静态规范（移入后在 `HANDOFF.md` 中删除或精简为一行引用，避免两处重复）。

**严禁**写入 `AGENTS.md` 的内容：进度、待办、临时 Bug 记录、未定型的探索性讨论、单次会话的操作日志。

**写入规则**：
- 先完整读取现有 `AGENTS.md`；按其现有标题结构归入对应章节，同一规则以最新决定替换旧描述，禁止重复追加。
- 未经本次会话明确决定，严禁删除或改写他人已有的规范条目。
- 若 `AGENTS.md` 不存在且本次有已定型内容，则创建，仅包含实际需要的章节（如 `## Tech Stack`、`## Structure`、`## Conventions`、`## Constraints`）。
- 正文规范统一使用英文撰写（遵循全局语言规范）。
- 若无满足条件的内容，**不要触碰** `AGENTS.md`。

## 3. 完成回复（严格遵守）

写入完成后，**仅回复以下内容**，不输出多余解释：

```
已合并更新 HANDOFF.md（更新区块：<实际更新的区块名>）
AGENTS.md：<已更新（<新增/修改的章节与要点，一行内>）| 无需更新>
```
