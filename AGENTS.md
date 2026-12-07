# Agent Auto-Sync Protocol

When the user asks to configure or sync Antigravity from this repository (e.g., "根据这个 git 库配置 antigravity" or "sync my antigravity config from this repo"):

1. Detect the operating system (`Windows` vs `macOS`/`Linux`).
2. If not already cloned locally, clone this repository to a local directory (or run `git pull` if already cloned).
3. Run the platform sync script:
   - **Windows**: `powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/sync.ps1`
   - **macOS / Linux**: `sh ./scripts/sync.sh`
   - Behavior: The script automatically syncs `GEMINI.md` (HANDOFF + `AGENTS.md` reminder + parallel scheduling + language rules), all 4 global subagents, the `/save` skill, and Agy Powertools settings (`settings.json` & `custom.css`). If Agy Powertools is not yet installed on this machine, the script automatically installs it from `https://github.com/WhiteBr1ck/agy-powertools.git` (pass `-InstallPowertools` / `--install-powertools` to force update, or `-SkipPowertools` / `--skip-powertools` to skip).
4. Do **not** force-quit the running Antigravity client.
5. Verify synced files and report the summary cleanly to the user, reminding them to open a new conversation (and restart Antigravity if Agy Powertools was freshly installed).
