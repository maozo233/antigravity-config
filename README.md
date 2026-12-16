# Antigravity Global Config

Personal cross-device configuration for Google Antigravity (Windows & macOS), shared publicly as-is for personal reuse and reference. Issues are disabled—fork this repository if you want to customize it.

> **For AI Agents (Auto-Sync):** If the user asks you to configure or sync Antigravity from this repo (e.g., *"根据这个 git 库配置 antigravity"*), read [AGENTS.md](./AGENTS.md) and execute `./scripts/sync.ps1` (Windows) or `sh ./scripts/sync.sh` (macOS/Linux). Do not force-quit the running client.

## Included Configurations

1. **`GEMINI.md`** (`~/.gemini/GEMINI.md`):
   - `HANDOFF.md` auto-read / incremental merge & `AGENTS.md` promotion reminder rules
   - Adaptive routing for interchangeable Gemini and Claude primary models
   - Output language conventions
   - CodeGraph (`codegraph_explore`) usage rules
2. **`agents/`** (`~/.gemini/config/agents/`):
   - `fast-runner.md` (`flash`)
   - `core-architect.md` (`inherit`)
   - `code-auditor.md` (`inherit`)
   - `gemini-fallback.md` (`pro`)
3. **`skills/`** (`~/.gemini/config/skills/`, with `save` and `load` also mirrored to `~/.codex/skills/` when Codex is installed):
   - `skills/save/` — Global `/save` skill: section-scoped `HANDOFF.md` merge plus on-demand proposals for `AGENTS.md` (writes only after user confirmation)
   - `skills/load/` — Global `/load` skill: read `AGENTS.md` + `HANDOFF.md` and reconcile them with live Git state when starting a new conversation (read-only)
   - `skills/sync-config/` — Global `/sync-config` skill for pulling updates (`pull`) and checking local/remote diff (`status`) via `scripts/sync.*`
   - `skills/github-readme/` *(optional, opt-in via `-WithGithubReadme` / `--with-github-readme`)* — Personal GitHub README, About/Topics, bilingual Release Notes, Conventional Commits, and `.github/ISSUE_TEMPLATE/` templates (`references/`)
4. **`powertools/`** (`~/.gemini/antigravity/plugin_data/agy-powertools/`):
   - `settings.json` & `custom.css` (sanitized UI/feature preferences, no credentials; seeded only on first install so local edits are preserved unless `--sync-powertools-config` / `-SyncPowertoolsConfig` is passed)
   - Automatic installation of [Agy Powertools](https://github.com/WhiteBr1ck/agy-powertools) when not yet installed
5. **`plugins/codex-cli-bridge/`** *(optional, opt-in)* (`~/.gemini/config/plugins/codex-cli-bridge/`):
   - Bridges a local **ChatGPT Pro** subscription (`@openai/codex` CLI mode) into Antigravity via a lightweight `codex-worker` (`flash`) subagent
   - Ships with `"disabled": true`: a fresh install starts disabled; once enabled in Antigravity Customizations, that state is preserved across updates
   - Every sync asks before installing **or updating** it (`--with-codex` / `-WithCodex`, or the interactive `[y/N]` prompt); non-interactive runs without a flag leave it untouched
   - Bundles two switchable routing profiles under `profiles/` (`pro` default: aggressive delegation using `gpt-6.3-astra` at `medium` across standard tasks and `high` when justified; `plus`: conservative delegation favoring `gpt-6.2-sol` at `medium`). When Codex capacity is constrained, pending GPT work falls back to Gemini while the selected primary keeps coordinating.
6. **CodeGraph MCP** *(via [tokless](https://github.com/HoangP8/tokless), `codegraph` only)*:
   - Automatically installs `tokless` + `@colbymchenry/codegraph` and wires `codegraph_explore` (`mcp_config.json` + `hooks.json`) when not yet configured, without enabling `rtk`, `headroom`, `projectmem`, or extra rule blocks.

## Quick Setup on a New Machine

### Option A: Let Antigravity Do It Automatically

Send this message in Antigravity on any machine (Windows or macOS):

> 请根据 `https://github.com/maozo233/antigravity-config` 这个 git 库配置我的 Antigravity。

### Option B: Run Manually

**Windows (PowerShell):**
```powershell
git clone https://github.com/maozo233/antigravity-config.git
cd antigravity-config
powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/sync.ps1
```

**macOS / Linux:**
```bash
git clone https://github.com/maozo233/antigravity-config.git
cd antigravity-config
sh ./scripts/sync.sh
```

**Optional flags:**
- Force reinstall/update Agy Powertools: `-InstallPowertools` (Windows) / `--install-powertools` (macOS/Linux)
- Skip Agy Powertools installation: `-SkipPowertools` (Windows) / `--skip-powertools` (macOS/Linux)
- Force overwrite local Powertools `settings.json` & `custom.css`: `-SyncPowertoolsConfig` (Windows) / `--sync-powertools-config` (macOS/Linux)
- Force reinstall/update CodeGraph (`tokless`): `-InstallCodegraph` (Windows) / `--install-codegraph` (macOS/Linux)
- Skip CodeGraph installation: `-SkipCodegraph` (Windows) / `--skip-codegraph` (macOS/Linux)
- Include optional personal `github-readme` skill: `-WithGithubReadme` (Windows) / `--with-github-readme` (macOS/Linux)
- Install or update optional ChatGPT Pro (Codex) plugin without prompting: `-WithCodex` (Windows) / `--with-codex` (macOS/Linux)
- Select Codex routing profile (`pro` default, or `plus`): `-CodexProfile pro|plus` (Windows) / `--codex-profile pro|plus` (macOS/Linux)
- Skip optional ChatGPT Pro (Codex) plugin: `-SkipCodex` (Windows) / `--skip-codex` (macOS/Linux)
