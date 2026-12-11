---
name: load
description: >-
  通过 /load 在新会话开始时读取项目根目录的 AGENTS.md 与 HANDOFF.md，并对照 Git 与文件系统的实际状态同步当前项目进度，输出精简的恢复摘要。
  Use when the user triggers /load or asks to resume / restore project context in a new conversation.
  Read-only: never modifies files and never starts implementing pending tasks on its own.
---

# Load — 恢复项目上下文并同步当前状态

当用户触发 `/load` 时，按以下流程**只读**执行，全程不修改任何文件。

## 0. 定位项目根目录
- 优先使用 `git rev-parse --show-toplevel`；非 Git 项目则使用当前活动工作区根目录。
- 若没有活动工作区，提示用户先打开项目或给出项目路径，然后停止。

## 1. 读取静态规范与交接文档
- 完整读取根目录的 `AGENTS.md`（项目规范、技术栈、目录结构、硬性禁令）。
- 完整读取根目录的 `HANDOFF.md`（各职能区块的进度、决策与待办）。
- 两者都不存在时：告知用户，给出基于 `git log` 与目录结构的简要项目概况，并建议在本次会话结束前执行 `/save`。

## 2. 对照实际状态同步（只读检查）
以单次合并的轻量命令完成，输出过长时只取摘要：
- **Git 状态**：当前分支、`git status --short`（未提交改动）、最近 10 条 `git log --oneline`。
- **交接后的新变化**：找出最后一次修改 `HANDOFF.md` 的提交（`git log -1 --format=%H -- HANDOFF.md`），列出其后的提交与改动文件；若 `HANDOFF.md` 未纳入 Git，则以其文件修改时间为基准比对。
- **关键文件核验**：确认 `HANDOFF.md` 中“已完成进度与关键文件”提到的路径是否仍然存在。
- **待办核对**：将 `下一步待办` 与交接后的新提交/改动对比，标记“疑似已完成”或“仍待办”。

## 3. 输出恢复摘要（保持精简，约 30 行以内）

```markdown
**项目**：<名称> · 分支 `<branch>` · <有/无>未提交改动

**规范要点**（来自 AGENTS.md，≤5 条）
- ...

**当前进度**（按 HANDOFF.md 区块）
- <区块>：...

**待办**
- [ ] <仍待办事项>
- [~] <疑似已完成事项>（依据：<提交或文件>）

**偏差提醒**（无则省略）
- HANDOFF.md 之后有 N 个新提交未记录 / 关键文件缺失 / 存在未提交改动
```

- 有偏差时，在末尾建议用户确认后执行 `/save` 同步交接文档。
- 最后一行询问用户本次要从哪项待办开始，**不要自行开始实施**。
