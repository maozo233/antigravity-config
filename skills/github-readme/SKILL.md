---
name: github-readme
description: >-
  为个人开源工具、独立产品、作品集网站与创意技术项目编写或重构 GitHub 仓库文档，涵盖个人 Profile / 仓库 About 与 Topics、中英双语 README、Figma 静动态图工作流、双语 Release Notes / Changelog、Conventional Commits 与 Issue 模板规范。
  Use when creating or updating a GitHub README, repo About/Topics, Release Notes, Changelog, or .github/ISSUE_TEMPLATE/. Don't use for project HANDOFF.md or internal AGENTS.md maintenance.
---

# GitHub 仓库与文档统一规范（V2）

适用于所有以 **Visual Designer & Creative Technologist**（兼顾 **Design Engineering** 与 **AI-Assisted Engineering**）身份主导的独立工具、桌面/Web 应用、作品集网站与创意技术实验仓库。目标是在 **30 秒内** 让设计负责人、工程团队与真实用户看懂「产品解决什么问题、视觉与交互水准如何、架构与工程取舍是什么、怎么跑起来」。

---

## 1. 核心原则（6 条反废话红线）

1. **先图后文**：首屏必须看到真实界面或高保真头图/演示动图，绝不让读者先读一大段安装步骤或文字列表。
2. **禁止简历式自述与口语化标签**：不单设大段「个人职责」自我表扬；对外统一使用 **AI-Assisted Engineering** 或 **Rapid Product Prototyping** 表达 AI 辅助工程协作，**禁用 `Vibe Coding`**，避免被误解为不可维护的玩具代码。
3. **不把内部研发规格写进 README**：底层常量、内部函数名、具体像素热区留在 `AGENTS.md` / `HANDOFF.md`，README 只写**用户能感知到的交互、状态与结果**。
4. **克制呈现工程判断**：用可读的语言交代性能预算、状态机边界、响应式适配、无障碍焦点与降级策略（如 `prefers-reduced-motion: reduce`、严格只读边界），这是与纯视觉作品集拉开层级的关键。
5. **绝不前后复读**：同一个特性在「预览」「演示」「设计与工程取舍」里各司其职，严禁换个说法写三遍，也不要在文末再写“已交付功能汇总”。
6. **诚实标注边界与排版一致**：依附于上游工具/插件的项目，必须在首屏下方与快速启动中醒目标注**前置必装依赖并附官方链接**；维护状态、迭代进度与已知限制如实写明；所有「中文 + 英文解释」组合一律不加括号，采用「中文 英文」空格分隔（色值、版本号、视频时长除外）。

---

## 2. GitHub Profile 与仓库 About / Topics 规范

### 个人主页 Profile
- **Bio**：克制呈现双轨主线，禁止技能平铺：
  `Visual Designer & Creative Technologist — Design Engineering, Real-Time Media & AI-Assisted Engineering.`
- **Pinned Repos（4–6 个）**：按「代表性独立工具 → 个人作品集网站 → 创意技术/交互实验」排序。

### 仓库 About（Description / Website / Topics）
- **Description（英文单句公式）**：`<What it is> — <Core UX / interactive value>. Built with <primary stack>.`
  - 简洁克制，不使用 `awesome / powerful / best` 或 `Vibe Coding`。
- **Website**：有线上可访问预览时填写，否则留空。
- **Topics（4–6 个）**：从以下 3 层各选 1–2 个，严禁堆砌：
  1. 领域：`design-engineering`、`creative-coding`、`ui-design`、`design-system`
  2. 技术栈：如 `webgl`、`touchdesigner`、`swiftui`、`electron`、`webview2`、`cloudflare-workers`
  3. 形态：如 `desktop-widget`、`web-app`、`lan-dashboard`、`interactive-media`

---

## 3. 视觉素材与 Figma 静/动态图制作规范

| 素材 | 建议画布 | 圆角 | 页面展示 | 说明 |
| --- | --- | --- | --- | --- |
| 应用图标 | `1024 × 1024` 原图（导出 `256px`） | 沿用原轮廓 | `width="132" height="132"` | 首屏居中，最上方 |
| 首屏头图 Hero | `1000 × 740`（中英文各一版） | `32px` 透明四角 | `width="75%"` | 左侧单行产品名 + 简短副标题，右侧完整主界面；`<source media="(max-width: 600px)">` 切换窄屏全图 |
| 2×2 功能预览 | `540 × 740`（同行等高） | `20px` 透明四角 | 2 列 `50%` 表格，图宽 `75%` | 上图 + 粗体功能名 + 一行用途说明，三者居中 |
| 交互动图 / 循环演示 | 按窗口比例，约 `4–6s` 循环 | 短边 `3.5%`（上限 `24px`） | 居中展示（`380–510px`） | 一次只演示一个动作；复杂滚动/微交互优先 **45fps** 保留清晰节奏；必须用 `<picture>` 配 `prefers-reduced-motion: reduce` 静态回退图 |

### Figma 优先的生产工作流
1. **组件实例单一来源**：静图、Hero 与动图均复用项目 Figma 中已校验的组件实例（`INSTANCE`），**严禁用脚本手绘近似 UI 拼凑**。
2. **交互动图优先 Figma 原生 Motion 导出**：在 `Motion — README Demos` 页面基于真实组件编排时间轴与缓动曲线 → `export_video` 导出 MP4 → `ffmpeg` 两遍调色板（`palettegen` + `paletteuse`）压轻量化循环 GIF（目标 `150KB–700KB`，锐利无重影）并截取静态回退 PNG；严禁后处理对透明图画半透明描边。
3. **深浅主题兼容**：圆角卡片与动图画布四角保持透明通道，不垫纯白底框，自然融入 GitHub 浅色与深色模式。

---

## 4. README 模板（双变体）

中英文分别成页（`README.md` 与 `README.en.md`），首屏互相链接，章节与配图严格一一对应。

### 变体 A：标准 7 节模板（独立工具 / 桌面与 Web 应用，标杆样本：`maozo233/powertools-lan`）
1. **首屏（居中）**：图标 → `<h1>项目名</h1>` → 两行简介（第 1 行定位，第 2 行环境/用途）→ 语言切换与页内快捷锚点（如 `简体中文 · English · 交互演示 · 快速启动 · Releases · Issues`）→ **shields.io 徽章栏**（单行居中 4–6 枚：`Release`、`License`、`Requires`、`Runtime/Stack`、`Platform`）→ 首屏头图。
2. **`## 为什么做 <项目名>`**：1 段 3–4 句说明痛点与解法；如有前置必装依赖，用 `> [!IMPORTANT]` 醒目标明并附上游链接；紧跟一行状态标签（如 `**Windows 10/11 & LAN · v1.0.7 · 严格只读**`）与 **2×2 功能预览表**。
3. **`## 交互演示`**：每项关键交互一个 `###` 小标题 + 2–3 句操作与可见结果说明 + 1 个居中动图（带 `prefers-reduced-motion: reduce` 静态回退）。
4. **`## 设计与工程取舍`**：**3 条**具体决策（粗体结论 + 1–2 句原因），优先从以下 4 个维度取材，不复述功能清单：
   - 渲染与性能约束（防掉帧、包体/帧率预算）
   - 交互反馈分层（高优告警 vs 轻提示、声音解耦）
   - 布局与自适应边界（动态最小宽度、深浅主题、双语长度适配）
   - 无障碍与降级策略（键盘焦点闭环、`prefers-reduced-motion`、只读/隐私边界）
5. **`## 架构与实现`**：
   - 第 1 段（3–4 句）：明确产品架构、信息层级、视觉/组件系统、交互规范与端到端验收由本人主导，通过 **AI-Assisted Engineering** 加速实现与测试验证；
   - 可选：1 张 **4–6 节点的极简 `mermaid` 架构/数据流图**（GitHub 原生渲染，自动适配深浅主题）；
   - 第 2 段：技术栈概要 + 2–4 个关键源码入口直链。
6. **`## 快速启动与限制`**：
   - 最小可运行步骤（便携包 / 命令行 / 源码构建）；
   - 2–3 条诚实的已知限制；
   - 按需附 1 个默认折叠的 `<details><summary>常见问题 Troubleshooting</summary>` 收纳 2–3 条高频排障（如自签名提示、端口占用、防火墙）；
   - 迭代中项目（如尚未 1.0 的工具）可附 3–5 行精简进度清单（`[x]` 已完成 / `[ ]` 进行中），成熟发版项目可省略。
7. **`## 许可与边界`**：许可协议、只读/隐私/非官方声明、配置文件路径说明；可克制附一行作品集入口。

### 变体 B：精简 4 节模板（作品集网站 / 创意编程 / 交互实验）
1. **首屏（居中）**：标题 + 一句话定位 + 在线预览 / 语言切换 + 实景动图或头图。
2. **`## 视觉与交互机制`**：核心版式、字体系统、实时渲染或交互原理（配合 1–2 段轻量演示）。
3. **`## 设计与工程取舍`**：2–3 条关键权衡（如零框架/静态性能、焦点管理、降级体验、资产托管策略）。
4. **`## 本地运行与许可`**：最小启动命令 + 隐私/资料占位说明 + 许可协议。

---

## 5. GitHub Release Notes、Changelog 与 Commit 规范

1. **Release 标题与 Tag**：
   - Tag 与 Release 标题统一使用纯语义化版本号（如 `v1.0.7`），不在标题里堆砌宣传语。
2. **Release 正文结构（中英双语、用 `---` 分隔）**：
   - **`## 中文更新说明`**：
     - 面向用户书写，不堆砌底层符号或像素常量；
     - `### 升级提示 / 前置要求`（存在前置依赖升级或破坏性变更时置于最前，可用 `> [!IMPORTANT]`）；
     - `### 新功能与增强`：每条以反引号模块作用域开头；
     - `### 视觉与交互打磨`（按需，涉及重要 UI/动效改版时单列，可附轻量对比图）；
     - `### 问题修复与性能优化`：同样以 `` `scope` `` 开头，点明根因与用户可见结果。
   - **`## English Release Notes`**：与中文逐段一一对应（`### Prerequisites / Upgrade Notice`、`### Features & Enhancements`、`### Design & UX Polish`、`### Bug Fixes & Performance`）。
   - **底部固定校验与对比**：
     - `### Checksums (SHA-256)`（发布二进制/压缩包时必附，与 `SHA256SUMS.txt` 一致）；
     - `**Full Changelog**: https://github.com/<owner>/<repo>/compare/<prev_tag>...<cur_tag>`。
3. **标准 `scope` 词表与 Commit 规范**：
   - 常用 `scope`：`` `ui` ``、`` `motion` ``、`` `layout` ``、`` `a11y` ``、`` `i18n` ``、`` `core` ``、`` `perf` ``、`` `state` ``、`` `sync` ``、`` `build` ``、`` `deps` ``；
   - Commit 采用 Conventional Commits（`feat(scope):`、`fix(scope):`、`style(scope):`、`refactor(scope):`、`docs:`、`release:`），英文简洁书写；对齐上游依赖版本时须在 Commit 与双语 Release Notes 中写明对齐版本号；
   - Release 附件仅上传终端用户所需分发包与 `SHA256SUMS.txt`，不上传本地签名证书或中间构建产物。

---

## 6. Issue 提交、模板与闭环规范

通用模板位于本 Skill 目录的 `references/` 下，新项目可直接复制到仓库的 `.github/ISSUE_TEMPLATE/`：
- [bug_report.yml](references/bug_report.yml)：环境版本、最小复现步骤、预期 vs 实际、截图/录屏、日志片段；
- [feature_proposal.yml](references/feature_proposal.yml)：使用场景与痛点、期望交互流程、非目标 Non-Goals；
- [design_polish.yml](references/design_polish.yml)：断点/页面、视觉与动效细节（对齐、字体、焦点态、降级态）、参考截图。

### 标题、标签与响应闭环
- **标题格式**：`[<scope>] 简明一句话描述问题或提案`（如 `[a11y] Restore keyboard focus ring only on Esc close`）。
- **精简 8 枚标准 Labels**：
  - 类型：`bug`、`enhancement`、`design-polish`、`perf`、`a11y`、`docs`
  - 状态：`triage`、`wontfix`
- **自动闭环**：Commit / PR 正文使用 `Closes #<id>` 或 `Fixes #<id>` 自动关闭对应 Issue；模板顶部简明注明个人维护、异步响应预期。

---

## 7. 发布前 9 项自检清单

- [ ] 仓库 About（英文单句 Description、4–6 个高信号 Topics、Website）与新定位一致，无 `Vibe Coding` 或技能平铺？
- [ ] 删掉所有「个人职责」长段与文末「已交付功能汇总」复读段？
- [ ] 首屏有单行标题 Hero 头图与快捷入口，中英文页面均可独立完整阅读？
- [ ] 所有静/动态图源自 Figma 组件实例（透明四角兼容深浅主题），动图带 `prefers-reduced-motion: reduce` 静态回退？
- [ ] 全文排查中英文 README、截图文案、启动命令、配置文件与包名，无残留旧项目名？
- [ ] 所有「中文 + 英文解释」组合均使用空格分隔、不加括号？
- [ ] 依附第三方软件/插件的项目已醒目标注前置依赖并附上游链接？
- [ ] Release 标题为纯版本号，正文按中英双语 + `` `scope` `` 分组 + SHA-256 + Full Changelog 编写，仅附核心分发包与校验文件？
- [ ] 已配置 `.github/ISSUE_TEMPLATE/` 与精简 Labels，且不含私有密钥、Token、本机敏感路径或夸大工程专长的措辞？
