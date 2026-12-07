# Antigravity Global Config

Personal cross-device configuration for Google Antigravity (Windows & macOS), containing:

- **`GEMINI.md`**: Global rules (`HANDOFF` lifecycle + `AGENTS.md` promotion prompt, adaptive multi-model parallel scheduling & fallback, and output language conventions).
- **`agents/`**: 4 global custom subagents (`fast-runner`, `core-architect`, `code-auditor`, `gemini-fallback`).
- **`skills/save/`**: Global `/save` skill for incremental, section-scoped `HANDOFF.md` updates.
- **Agy Powertools**: Optional automated installation via the official repository ([WhiteBr1ck/agy-powertools](https://github.com/WhiteBr1ck/agy-powertools)).

## Directory Layout

```text
.
├── GEMINI.md               -> ~/.gemini/GEMINI.md
├── agents/                 -> ~/.gemini/config/agents/
│   ├── fast-runner.md
│   ├── core-architect.md
│   ├── code-auditor.md
│   └── gemini-fallback.md
├── skills/
│   └── save/
│       └── SKILL.md        -> ~/.gemini/config/skills/save/SKILL.md
└── scripts/
    ├── sync.ps1            # Windows sync & optional Powertools installer
    └── sync.sh             # macOS / Linux sync & optional Powertools installer
```

## Quick Setup on a New Machine

### Windows (PowerShell)

```powershell
git clone <your-private-repo-url> antigravity-config
cd antigravity-config

# Sync rules, subagents, and /save skill
powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/sync.ps1

# Sync everything AND install/update Agy Powertools
powershell -NoProfile -ExecutionPolicy Bypass -File ./scripts/sync.ps1 -InstallPowertools
```

### macOS / Linux

```bash
git clone <your-private-repo-url> antigravity-config
cd antigravity-config

# Sync rules, subagents, and /save skill
sh ./scripts/sync.sh

# Sync everything AND install/update Agy Powertools
sh ./scripts/sync.sh --install-powertools
```

## Updating From a Machine

1. Edit the files in this repo (or copy updated files back from `~/.gemini/`).
2. Run the sync script locally to apply changes.
3. Commit and push to your private remote.
4. On your other machine, run `git pull` followed by the sync script.

## Installing Agy Powertools via Agent Prompt (Alternative)

If you prefer letting Antigravity install Agy Powertools interactively:

> Please install Agy Powertools from https://github.com/WhiteBr1ck/agy-powertools. Read its README and docs/INSTALL_AGENT.md first, run the official unified installer using existing Node.js or Antigravity's bundled runtime, preserve all other plugins/accounts/chats, do not force-quit the current client, and report the installed version.
