---
name: sync-config
description: >-
  双向同步个人 Antigravity 全局配置仓库（maozo233/antigravity-config），支持拉取更新并应用到本机（pull）、将本机修改回写并推送至 GitHub（push）以及检查本地与远端差异（status）。
  Use when the user invokes /sync-config or asks to pull, push, sync, or check status of their Antigravity global config across devices.
---

# Sync Config — 双向同步 Antigravity 全局配置

固定同步仓库：`https://github.com/maozo233/antigravity-config`
默认本地路径：`~/.gemini/antigravity/scratch/antigravity-config`（Windows 为 `C:\Users\<User>\.gemini\antigravity\scratch\antigravity-config`）。

根据用户意图选择对应模式（未明确指定方向时默认为 **pull**）：

---

## 模式 1：Pull（拉取远端并应用到本机，默认）

1. **定位或克隆仓库**：
   - 检查 `~/.gemini/antigravity/scratch/antigravity-config` 是否存在；若不存在，执行 `git clone https://github.com/maozo233/antigravity-config.git`。
   - 检查 `git status -s`：若仓库有未提交的本地修改，先停止并告知用户，避免覆盖。
   - 执行 `git pull --ff-only`。
2. **确认可选 Codex 插件**：
   - 若用户本轮已明确说明要更新/包含或跳过 `codex-cli-bridge`，直接沿用其选择；
   - 否则先询问一句是否一并安装/更新 `codex-cli-bridge`（默认跳过）。
3. **执行跨平台同步脚本**：
   - **Windows**：`powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/sync.ps1`（按确认结果附加 `-WithCodex` 或 `-SkipCodex`；若用户指定切换订阅档位，附加 `-CodexProfile pro` 或 `-CodexProfile plus`，默认 `pro`）
   - **macOS / Linux**：`sh ./scripts/sync.sh`（按确认结果附加 `--with-codex` 或 `--skip-codex`；若用户指定切换订阅档位，附加 `--codex-profile pro` 或 `--codex-profile plus`，默认 `pro`）
4. **收尾汇报**：
   - 不强制退出当前 Antigravity 客户端。
   - 简洁列出本次拉取的提交与同步的项目，提醒新开对话生效。

---

## 模式 2：Push（将本机配置回写仓库并推送 GitHub）

1. **前置检查**：
   - 进入本地仓库，执行 `git fetch origin` 并检查是否落后于 `origin/main`；若落后，先提示用户合并或拉取，禁止强推。
2. **安全导出本机配置**：
   - **Windows**：`powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/export.ps1`
   - **macOS / Linux**：`sh ./scripts/export.sh`
   - 导出脚本仅收集受管的干净配置（`GEMINI.md`、`agents/`、`skills/`、`powertools/settings.json`、`powertools/custom.css`、`plugins/codex-cli-bridge/`），**严禁**将 `config.json`、`mcp_config.json`、`hooks.json`、任何 Token/凭据、缓存或日志写入仓库。
3. **审查与提交推送**：
   - 执行 `git status -s` 与 `git diff --stat`；若无改动，直接告知「本机与仓库已一致」。
   - 检查 diff 中是否混入敏感信息或本机绝对路径（若有，先清理或提示用户）。
   - 使用简洁规范的英文 Conventional Commit 信息提交并执行 `git push origin main`。
   - 汇报已推送的 commit hash 与变更文件列表。

---

## 模式 3：Status（仅只读检查差异）

1. 执行 `git fetch origin` 与 `git status -sb`，报告本地仓库与 `origin/main` 的领先/落后提交数。
2. 对比本机 `~/.gemini/GEMINI.md`、`agents/`、`skills/` 与仓库对应文件是否存在差异，列出有差异的文件，不做任何写入。
