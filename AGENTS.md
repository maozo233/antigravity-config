# Agent Auto-Sync Protocol

When the user asks to configure or sync Antigravity from this repository (e.g., "根据这个 git 库配置 antigravity" or "sync my antigravity config from this repo"):

1. Detect the operating system (`Windows` vs `macOS`/`Linux`).
2. If not already cloned locally, clone this repository to a local directory (or run `git pull` if already cloned).
3. Before running the sync script, **always** ask the user one quick confirmation question about the optional **ChatGPT Pro (`codex-cli-bridge`)** plugin, even when it is already installed. Never pass `--with-codex` / `-WithCodex` without an explicit yes in the current conversation:
   - Not installed (`~/.gemini/config/plugins/codex-cli-bridge/plugin.json` missing): ask whether to **install** it (it starts disabled).
   - Already installed: ask whether to **update** it (its current enabled/disabled state is preserved).
   - Default when unanswered: skip (`--skip-codex` / `-SkipCodex`).
4. Run the platform sync script:
   - **Windows**: `powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/sync.ps1` (append `-WithCodex` if the user opted in, otherwise `-SkipCodex`)
   - **macOS / Linux**: `sh ./scripts/sync.sh` (append `--with-codex` if the user opted in, otherwise `--skip-codex`)
   - Behavior: The script automatically syncs `GEMINI.md` (HANDOFF + `AGENTS.md` reminder + adaptive routing + language + CodeGraph rules), all 4 global subagents, the `/save`, `/load`, and `/sync-config` skills (skipping personal `github-readme` unless `-WithGithubReadme` / `--with-github-readme` is explicitly requested), and Agy Powertools settings (`settings.json` & `custom.css` are seeded only when missing so local toggles are preserved; pass `-SyncPowertoolsConfig` / `--sync-powertools-config` to force overwrite). If Agy Powertools is not yet installed on this machine, the script automatically installs it from `https://github.com/WhiteBr1ck/agy-powertools.git` (pass `-InstallPowertools` / `--install-powertools` to force update, or `-SkipPowertools` / `--skip-powertools` to skip). If CodeGraph is not yet wired in `mcp_config.json`, the script installs `tokless` and wires `--tools codegraph` only (no `rtk` / `headroom` / `projectmem`, pass `-InstallCodegraph` / `--install-codegraph` to force update or `-SkipCodegraph` / `--skip-codegraph` to skip). Only when `-WithCodex` / `--with-codex` is passed does it install or update `plugins/codex-cli-bridge/`. The manifest ships with `"disabled": true`, so a fresh install starts disabled; once the user enables it in Antigravity Customizations, that choice overrides the manifest and survives later updates. Never toggle the plugin state yourself.
5. Do **not** force-quit the running Antigravity client.
6. Verify synced files and report the summary cleanly to the user, reminding them to open a new conversation (and restart Antigravity if Agy Powertools was freshly installed; if `codex-cli-bridge` was newly installed, remind them it is disabled by default, that they can enable it in Antigravity Customizations, and to run `npm install -g @openai/codex && codex login` first).
