---
name: sync-config
description: >-
  从个人 Antigravity 全局配置仓库（maozo233/antigravity-config）拉取最新配置并应用到本机（pull），或只读检查本地与远端差异（status）。
  Use when the user invokes /sync-config or asks to pull, sync, or check status of their Antigravity global config across devices.
---

# Sync Config — 同步 Antigravity 全局配置

固定同步仓库：`https://github.com/maozo233/antigravity-config`
默认本地路径：`~/.gemini/antigravity/scratch/antigravity-config`（Windows 为 `C:\Users\<User>\.gemini\antigravity\scratch\antigravity-config`）。

根据用户意图选择对应模式（未明确指定时默认为 **pull**）：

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
   - **Windows**：`powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/sync.ps1`（按确认结果附加 `-WithCodex` 或 `-SkipCodex`；若用户指定切换订阅档位，附加 `-CodexProfile none|plus|pro`，默认 `pro`；若用户要求更新 kele 上游 8 个技能，附加 `-UpdateKeleUpstream`；若用户明确要求同步个人 `github-readme` 技能，附加 `-WithGithubReadme`）
   - **macOS / Linux**：`sh ./scripts/sync.sh`（按确认结果附加 `--with-codex` 或 `--skip-codex`；若用户指定切换订阅档位，附加 `--codex-profile none|plus|pro`，默认 `pro`；若用户要求更新 kele 上游 8 个技能，附加 `--update-kele-upstream`；若用户明确要求同步个人 `github-readme` 技能，附加 `--with-github-readme`）
4. **收尾汇报**：
   - 不强制退出当前 Antigravity 客户端。
   - 简洁列出本次拉取的提交与同步的项目，提醒新开对话生效。

---

## 模式 2：Status（仅只读检查差异）

1. 执行 `git fetch origin` 与 `git status -sb`，报告本地仓库与 `origin/main` 的领先/落后提交数。
2. 对比本机 `~/.gemini/GEMINI.md`、`agents/`、`skills/` 与仓库对应文件是否存在差异，列出有差异的文件，不做任何写入。
