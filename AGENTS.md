# Agent Auto-Sync Protocol

When the user asks to configure or sync Antigravity from this repository (e.g., "根据这个 git 库配置 antigravity" or "sync my antigravity config from this repo"):

1. Detect the operating system (`Windows` vs `macOS`/`Linux`).
2. If not already cloned locally, clone this repository to a local directory (or run `git pull` if already cloned).
3. Before running the sync script, ask the user one quick confirmation question: whether they want to mount the optional **ChatGPT Plus (`codex-plus-bridge`)** subagent plugin on this machine (default: skip unless confirmed).
4. Run the platform sync script:
   - **Windows**: `powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/sync.ps1` (append `-WithCodex` only if the user opted in, or `-SkipCodex` to explicitly skip)
   - **macOS / Linux**: `sh ./scripts/sync.sh` (append `--with-codex` only if the user opted in, or `--skip-codex` to explicitly skip)
   - Behavior: The script automatically syncs `GEMINI.md` (HANDOFF + `AGENTS.md` reminder + parallel scheduling + language rules), all 4 global subagents, the `/save` and `/github-readme` skills, and Agy Powertools settings (`settings.json` & `custom.css`). If Agy Powertools is not yet installed on this machine, the script automatically installs it from `https://github.com/WhiteBr1ck/agy-powertools.git` (pass `-InstallPowertools` / `--install-powertools` to force update, or `-SkipPowertools` / `--skip-powertools` to skip). When `-WithCodex` / `--with-codex` is passed (or the machine already has `codex-plus-bridge` mounted), it also syncs `plugins/codex-plus-bridge/` (which ships with `"disabled": true` by default).
5. Do **not** force-quit the running Antigravity client.
6. Verify synced files and report the summary cleanly to the user, reminding them to open a new conversation (and restart Antigravity if Agy Powertools was freshly installed; if `codex-plus-bridge` was newly mounted, remind them to run `npm install -g @openai/codex && codex login` and enable the plugin in Antigravity Customizations).
