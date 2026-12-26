# Antigravity Global Config

Personal cross-device configuration for Google Antigravity (Windows & macOS), shared publicly as-is for personal reuse and reference. Issues are disabled—fork this repository if you want to customize it.

> **For AI Agents (Auto-Sync):** If the user asks you to configure or sync Antigravity from this repo (e.g., *"根据这个 git 库配置 antigravity"*), read [AGENTS.md](./AGENTS.md) and execute `./scripts/sync.ps1` (Windows) or `sh ./scripts/sync.sh` (macOS/Linux). Do not force-quit the running client.

## Included Configurations

1. **`GEMINI.md`** (`~/.gemini/GEMINI.md`):
   - Minimal `HANDOFF.md` short-term session/compact handoff rules (no `AGENTS.md` nagging)
   - Adaptive model routing across active primary, `fast-runner`, `gemini-fallback`, and `codex-worker`
   - Output language conventions
   - CodeGraph (`codegraph_explore`) usage rules
2. **`agents/`** (`~/.gemini/config/agents/`):
   - `fast-runner.md` (`flash` / Gemini Helium — test/build execution, log compression, parallel bounded edits)
   - `gemini-fallback.md` (`pro` / Gemini Neon — read-only large-context sweeps and rate-limit fallback)
3. **`skills/`** (`~/.gemini/config/skills/`, with `save` and `load` also mirrored to `~/.codex/skills/` when Codex is installed):
   - `skills/kele/` & `skills/dune-init/` — Project scaffolding, planning, spec audit, hooks guardrails, and comment cleanup adapted from [kuidream/kele-ai-skills](https://github.com/kuidream/kele-ai-skills) (grokbot, gstack, and `poteto-mode` stripped; review wired to `codex-worker`), plus automatic installation of its 7 curated upstream skills (`grill-with-docs`, `improve-codebase-architecture`, `architect`, `interrogate`, `create-verification-skill`, `maintain-verification-skill`, `tdd`)
   - `skills/save/` — Global `/save` skill: ultra-minimal `HANDOFF.md` merge for `/compact` and cross-session handoff
   - `skills/load/` — Global `/load` skill: read `AGENTS.md` + `HANDOFF.md` and reconcile them with live Git state when starting a new conversation (read-only)
   - `skills/sync-config/` — Global `/sync-config` skill for pulling updates (`pull`) and checking local/remote diff (`status`) via `scripts/sync.*`
   - `skills/github-readme/` *(optional, opt-in via `-WithGithubReadme` / `--with-github-readme`)* — Personal GitHub README, About/Topics, bilingual Release Notes, Conventional Commits, and `.github/ISSUE_TEMPLATE/` templates (`references/`)
3. **`powertools/`** (`~/.gemini/antigravity/plugin_data/agy-powertools/`):
   - `settings.json` & `custom.css` (sanitized UI/feature preferences, no credentials; seeded only on first install so local edits are preserved unless `--sync-powertools-config` / `-SyncPowertoolsConfig` is passed)
   - Automatic installation of [Agy Powertools](https://github.com/WhiteBr1ck/agy-powertools) when not yet installed
4. **`plugins/codex-cli-bridge/`** *(optional, opt-in)* (`~/.gemini/config/plugins/codex-cli-bridge/`):
   - Bridges a local OpenAI Codex CLI (`@openai/codex`) into Antigravity via `codex-worker` (`flash`), supporting `low` / `medium` / `high` / `xhigh` reasoning efforts
   - Ships with `"disabled": true`: a fresh install starts disabled; once enabled in Antigravity Customizations, that state is preserved across updates
   - Bundles three switchable routing profiles under `profiles/`:
     - `pro` *(default)*: Aggressive delegation using `gpt-6.3-astra` (`medium` default, `high` for tough bugs/audits/tradeoffs)
     - `plus`: Selective delegation using `gpt-6.3-astra` (`low` for routine bounded work, `medium` for complex work & reviews; no auto-escalation to `high`)
     - `none`: On-demand only (invokes `codex-worker` only when explicitly requested by the user)
   - Supports per-turn overrides in chat (e.g., `"这轮用 6.3 high"`, `"把 codex 切到 plus"`) and falls back to the native pool on rate limits
5. **CodeGraph MCP** *(via [tokless](https://github.com/HoangP8/tokless), `codegraph` only)*:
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
- Force update `kele`'s 7 upstream skills (`mattpocock` + `pstack`, excluding `poteto-mode`): `-UpdateKeleUpstream` (Windows) / `--update-kele-upstream` (macOS/Linux)
- Skip `kele`'s 7 upstream skills: `-SkipKeleUpstream` (Windows) / `--skip-kele-upstream` (macOS/Linux)
- Include optional personal `github-readme` skill: `-WithGithubReadme` (Windows) / `--with-github-readme` (macOS/Linux)
- Install or update optional Codex CLI plugin without prompting: `-WithCodex` (Windows) / `--with-codex` (macOS/Linux)
- Select Codex routing profile (`pro` default, `plus`, or `none`): `-CodexProfile pro|plus|none` (Windows) / `--codex-profile pro|plus|none` (macOS/Linux)
- Skip optional Codex CLI plugin: `-SkipCodex` (Windows) / `--skip-codex` (macOS/Linux)

## Updating `kele` From Upstream (Maintainer)

```bash
python scripts/update-kele.py
```

Pulls `kuidream/kele-ai-skills` latest `main`, replaces `skills/kele/` and `skills/dune-init/`, automatically strips `grokbot` / `sandbox-prompt.md`, wires `codex-worker` review, and records the upstream commit in `skills/kele/.upstream-rev`.
