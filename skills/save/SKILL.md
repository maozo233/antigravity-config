---
name: save
description: >-
  通过 /save 将当前会话的短期进度、刚完成的事项与下一步待办以极简格式局部合并更新至项目根目录的 HANDOFF.md，仅用于 /compact 前后或跨会话交接。
  Use when the user triggers /save or asks to persist session progress before compacting or switching conversations. Don't use for modifying AGENTS.md or writing long-term specs.
---

# Save — 极简更新项目 HANDOFF.md

当用户触发 `/save` 或需要在 `/compact` / 切换会话前保存短期交接状态时，严格按以下流程执行：

## 执行流程

1. **前置读取**
   - 检查当前项目根目录下是否存在 `HANDOFF.md`。
   - 若存在，完整读取现有内容；若不存在，则自动创建。

2. **自动归类**
   - 根据当前会话内容归入对应职能区块（默认 `## Design`、`## Dev` 或 `## General`；已有自定义区块则沿用）。

3. **极简合并与去重**
   - 仅记录短期交接所需的 3 项状态，单区块保持高度精炼（整份文件尽量控制在几十行内）：
     - 同事项用最新状态覆盖替换旧描述，禁止追加历史日志。
     - 已完成待办从 `下一步待办` 移除并归入 `本阶段已做`。
     - 未涉及的其他区块原封不动保留。
   - **严禁写入**：长期架构说明、设计规范、技术栈介绍、目录结构或外部约束（这些归 `/kele` 与项目文档体系管）。
   - **严禁修改 `AGENTS.md`**，也不再主动提醒更新 `AGENTS.md`。

4. **固定极简区块结构**

```markdown
## <区块名>

### 当前阶段
- <一句话说明当前目标与所处阶段/阻塞点>

### 本阶段已做与关键文件
- ...

### 下一步待办
- ...
```

5. **完成回复（严格遵守）**
   - 写入完成后，**仅回复以下内容**，不要输出多余解释：
     `已合并更新 HANDOFF.md（更新区块：<实际更新的区块名>）`
