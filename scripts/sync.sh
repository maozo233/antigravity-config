#!/usr/bin/env sh
set -eu

INSTALL_POWERTOOLS=0
SKIP_POWERTOOLS=0
SYNC_POWERTOOLS_CONFIG=0
INSTALL_CODEGRAPH=0
SKIP_CODEGRAPH=0
UPDATE_KELE_UPSTREAM=0
SKIP_KELE_UPSTREAM=0
WITH_GITHUB_README=0
WITH_CODEX=0
SKIP_CODEX=0
CODEX_PROFILE="pro"
while [ "$#" -gt 0 ]; do
  case "$1" in
    --install-powertools) INSTALL_POWERTOOLS=1 ;;
    --skip-powertools) SKIP_POWERTOOLS=1 ;;
    --sync-powertools-config) SYNC_POWERTOOLS_CONFIG=1 ;;
    --install-codegraph) INSTALL_CODEGRAPH=1 ;;
    --skip-codegraph) SKIP_CODEGRAPH=1 ;;
    --update-kele-upstream) UPDATE_KELE_UPSTREAM=1 ;;
    --skip-kele-upstream) SKIP_KELE_UPSTREAM=1 ;;
    --with-github-readme) WITH_GITHUB_README=1 ;;
    --with-codex) WITH_CODEX=1 ;;
    --skip-codex) SKIP_CODEX=1 ;;
    --codex-profile=*) CODEX_PROFILE="${1#*=}" ;;
    --codex-profile)
      shift
      CODEX_PROFILE="${1:-}"
      ;;
    *)
      echo "Unknown option: $1" >&2
      echo "Usage: sh ./scripts/sync.sh [--install-powertools | --skip-powertools] [--sync-powertools-config] [--install-codegraph | --skip-codegraph] [--update-kele-upstream | --skip-kele-upstream] [--with-github-readme] [--with-codex | --skip-codex] [--codex-profile none|plus|pro]" >&2
      exit 1
      ;;
  esac
  shift
done
case "$CODEX_PROFILE" in
  none|plus|pro) ;;
  *)
    echo "Invalid --codex-profile: $CODEX_PROFILE (expected 'none', 'plus', or 'pro')" >&2
    exit 1
    ;;
esac

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(dirname -- "$SCRIPT_DIR")"
GEMINI_DIR="$HOME/.gemini"
CONFIG_DIR="$GEMINI_DIR/config"
AGENTS_DIR="$CONFIG_DIR/agents"
SKILLS_DIR="$CONFIG_DIR/skills"
POWERTOOLS_PLUGIN_DIR="$CONFIG_DIR/plugins/agy-powertools"
POWERTOOLS_DATA_DIR="$GEMINI_DIR/antigravity/plugin_data/agy-powertools"

mkdir -p "$GEMINI_DIR" "$AGENTS_DIR" "$SKILLS_DIR" "$POWERTOOLS_DATA_DIR"

# 1. Sync global rules (GEMINI.md: HANDOFF + AGENTS.md reminder + parallel scheduling + language)
cp -f "$REPO_ROOT/GEMINI.md" "$GEMINI_DIR/GEMINI.md"
echo "[OK] Synced GEMINI.md -> $GEMINI_DIR/GEMINI.md"

# 2. Sync global subagents (fast-runner, gemini-fallback) & remove deprecated ones
for legacy in pro-planner.md claude-auditor.md high-auditor.md core-architect.md code-auditor.md; do
  if [ -f "$AGENTS_DIR/$legacy" ]; then
    rm -f "$AGENTS_DIR/$legacy"
    echo "[CLEAN] Removed legacy agent: $legacy"
  fi
done

if [ -d "$REPO_ROOT/agents" ]; then
  for agent_file in "$REPO_ROOT/agents"/*.md; do
    [ -f "$agent_file" ] || continue
    base="$(basename "$agent_file")"
    cp -f "$agent_file" "$AGENTS_DIR/$base"
    echo "[OK] Synced agent -> $AGENTS_DIR/$base"
  done
fi

# 3. Sync global skills (github-readme is opt-in via --with-github-readme)
for skill_dir in "$REPO_ROOT/skills"/*; do
  [ -d "$skill_dir" ] || continue
  skill_name="$(basename "$skill_dir")"
  if [ "$skill_name" = "github-readme" ] && [ "$WITH_GITHUB_README" -eq 0 ]; then
    echo "[INFO] Skipped optional skill: github-readme (pass --with-github-readme to install/update)"
    continue
  fi
  mkdir -p "$SKILLS_DIR/$skill_name"
  cp -R "$skill_dir/." "$SKILLS_DIR/$skill_name/"
  echo "[OK] Synced skill -> $SKILLS_DIR/$skill_name"
done

# 3b. Mirror cross-tool skills into ~/.codex/skills if Codex is installed
CODEX_HOME_DIR="$HOME/.codex"
if [ -d "$CODEX_HOME_DIR" ]; then
  CODEX_SKILLS_DIR="$CODEX_HOME_DIR/skills"
  mkdir -p "$CODEX_SKILLS_DIR"
  MIRROR_LIST="save load"
  if [ "$WITH_GITHUB_README" -eq 1 ]; then
    MIRROR_LIST="$MIRROR_LIST github-readme"
  fi
  for skill_name in $MIRROR_LIST; do
    if [ -d "$REPO_ROOT/skills/$skill_name" ]; then
      mkdir -p "$CODEX_SKILLS_DIR/$skill_name"
      cp -R "$REPO_ROOT/skills/$skill_name/." "$CODEX_SKILLS_DIR/$skill_name/"
      echo "[OK] Mirrored Codex skill -> $CODEX_SKILLS_DIR/$skill_name"
    fi
  done
fi

# 3c. Remove deprecated poteto-mode & install/update kele's 7 curated upstream skills (mattpocock + pstack)
for stale_poteto in "$SKILLS_DIR/poteto-mode" "$HOME/.agents/skills/poteto-mode"; do
  if [ -d "$stale_poteto" ]; then
    rm -rf "$stale_poteto"
    echo "[CLEAN] Removed deprecated skill: $stale_poteto"
  fi
done

KELE_UPSTREAM_SCRIPT="$REPO_ROOT/skills/kele/scripts/sync_upstream.py"
KELE_UPSTREAM_READY=0
if [ -f "$SKILLS_DIR/architect/SKILL.md" ] && [ -f "$SKILLS_DIR/grill-with-docs/SKILL.md" ]; then
  KELE_UPSTREAM_READY=1
fi
if [ -f "$KELE_UPSTREAM_SCRIPT" ] && [ "$SKIP_KELE_UPSTREAM" -eq 0 ] && { [ "$UPDATE_KELE_UPSTREAM" -eq 1 ] || [ "$KELE_UPSTREAM_READY" -eq 0 ]; }; then
  KELE_ACTION="install"
  [ "$UPDATE_KELE_UPSTREAM" -eq 1 ] && KELE_ACTION="update"
  echo "[INFO] Running kele upstream skills $KELE_ACTION (mattpocock + pstack) ..."
  if command -v python3 >/dev/null 2>&1; then
    python3 "$KELE_UPSTREAM_SCRIPT" "$KELE_ACTION"
  else
    python "$KELE_UPSTREAM_SCRIPT" "$KELE_ACTION"
  fi
  # Mirror into Antigravity's global ~/.gemini/config/skills/ directory
  AGENTS_SKILLS_ROOT="$HOME/.agents/skills"
  for up_name in grill-with-docs improve-codebase-architecture architect interrogate create-verification-skill maintain-verification-skill tdd; do
    if [ -d "$AGENTS_SKILLS_ROOT/$up_name" ]; then
      mkdir -p "$SKILLS_DIR/$up_name"
      cp -R "$AGENTS_SKILLS_ROOT/$up_name/." "$SKILLS_DIR/$up_name/"
      echo "[OK] Synced upstream skill -> $SKILLS_DIR/$up_name"
    fi
  done
else
  echo "[INFO] Kele upstream skills already installed (or skipped; pass --update-kele-upstream to refresh)."
fi

# 4. Install/update Agy Powertools automatically if missing (or forced)
if [ "$SKIP_POWERTOOLS" -eq 0 ] && { [ "$INSTALL_POWERTOOLS" -eq 1 ] || [ ! -f "$POWERTOOLS_PLUGIN_DIR/plugin.json" ]; }; then
  TEMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TEMP_DIR"' EXIT INT TERM
  echo "[INFO] Installing Agy Powertools from GitHub into $TEMP_DIR ..."
  git clone --depth 1 https://github.com/WhiteBr1ck/agy-powertools.git "$TEMP_DIR"
  (cd "$TEMP_DIR" && sh ./install.sh)
  echo "[OK] Agy Powertools installed."
else
  echo "[INFO] Agy Powertools already installed (or skipped)."
fi

# 5. Seed Agy Powertools settings & custom.css on first install only (preserve local edits unless forced)
for cfg in settings.json custom.css; do
  if [ -f "$REPO_ROOT/powertools/$cfg" ]; then
    if [ "$SYNC_POWERTOOLS_CONFIG" -eq 1 ] || [ ! -f "$POWERTOOLS_DATA_DIR/$cfg" ]; then
      cp -f "$REPO_ROOT/powertools/$cfg" "$POWERTOOLS_DATA_DIR/$cfg"
      echo "[OK] Synced Powertools config -> $POWERTOOLS_DATA_DIR/$cfg"
    else
      echo "[INFO] Kept existing Powertools config unchanged: $POWERTOOLS_DATA_DIR/$cfg (pass --sync-powertools-config to overwrite)"
    fi
  fi
done

# 6. Install/wire CodeGraph via tokless if missing (or forced), then re-sync clean GEMINI.md
MCP_CONFIG_PATH="$CONFIG_DIR/mcp_config.json"
CODEGRAPH_WIRED=0
if [ -f "$MCP_CONFIG_PATH" ] && grep -q '"codegraph"' "$MCP_CONFIG_PATH" 2>/dev/null; then
  CODEGRAPH_WIRED=1
fi
if [ "$SKIP_CODEGRAPH" -eq 0 ] && { [ "$INSTALL_CODEGRAPH" -eq 1 ] || [ "$CODEGRAPH_WIRED" -eq 0 ]; }; then
  if ! command -v tokless >/dev/null 2>&1; then
    echo "[INFO] Installing tokless CLI ..."
    CI=1 curl -fsSL https://raw.githubusercontent.com/HoangP8/tokless/main/scripts/install.sh | bash
    export PATH="$HOME/.local/bin:$PATH"
  fi
  echo "[INFO] Wiring CodeGraph for Antigravity via tokless ..."
  tokless --agents antigravity --tools codegraph --no-autostart --no-project
  # Re-apply repo GEMINI.md to strip any extra default blocks (e.g. Principles) appended by tokless
  cp -f "$REPO_ROOT/GEMINI.md" "$GEMINI_DIR/GEMINI.md"
  echo "[OK] Wired CodeGraph and restored clean GEMINI.md"
else
  echo "[INFO] CodeGraph already wired (or skipped)."
fi

# Ensure .codegraph/ is ignored globally by Git
GLOBAL_IGNORE="$(git config --global core.excludesfile || true)"
if [ -z "$GLOBAL_IGNORE" ]; then
  GLOBAL_IGNORE="$HOME/.gitignore_global"
  git config --global core.excludesfile "$GLOBAL_IGNORE"
else
  case "$GLOBAL_IGNORE" in
    "~/"*) GLOBAL_IGNORE="$HOME/${GLOBAL_IGNORE#\~/}" ;;
  esac
fi
touch "$GLOBAL_IGNORE"
if ! grep -Fxq ".codegraph/" "$GLOBAL_IGNORE" 2>/dev/null; then
  printf "\n.codegraph/\n" >> "$GLOBAL_IGNORE"
  echo "[OK] Added .codegraph/ -> $GLOBAL_IGNORE"
fi

# 7. Optional: install or update the ChatGPT Pro (Codex) subagent plugin.
#    Always asks (install AND update) unless --with-codex / --skip-codex is given.
#    Non-interactive runs without a flag skip it and leave any existing copy untouched.
#    plugin.json ships with "disabled": true, so a fresh install starts disabled; once the
#    user enables it in Antigravity Customizations, that choice wins over the manifest and
#    survives later updates.
CODEX_SRC_DIR="$REPO_ROOT/plugins/codex-cli-bridge"
CODEX_DST_DIR="$CONFIG_DIR/plugins/codex-cli-bridge"
LEGACY_CODEX_DIR="$CONFIG_DIR/plugins/codex-plus-bridge"
if [ -d "$CODEX_SRC_DIR" ] && [ "$SKIP_CODEX" -eq 0 ]; then
  CODEX_INSTALLED=0
  if [ -f "$CODEX_DST_DIR/plugin.json" ] || [ -f "$LEGACY_CODEX_DIR/plugin.json" ]; then
    CODEX_INSTALLED=1
  fi
  if [ "$CODEX_INSTALLED" -eq 1 ]; then CODEX_ACTION="Update"; else CODEX_ACTION="Install"; fi

  MOUNT_CODEX=0
  if [ "$WITH_CODEX" -eq 1 ]; then
    MOUNT_CODEX=1
  elif [ -t 0 ]; then
    printf "%s optional ChatGPT Pro (codex-cli-bridge) plugin? [y/N]: " "$CODEX_ACTION"
    read -r REPLY || REPLY=""
    case "$REPLY" in
      y|Y|yes|YES) MOUNT_CODEX=1 ;;
    esac
  fi

  if [ "$MOUNT_CODEX" -eq 1 ]; then
    if [ -d "$LEGACY_CODEX_DIR" ]; then
      rm -rf "$LEGACY_CODEX_DIR"
      echo "[CLEAN] Removed legacy plugin directory: codex-plus-bridge"
    fi
    mkdir -p "$CODEX_DST_DIR"
    cp -R "$CODEX_SRC_DIR/." "$CODEX_DST_DIR/"
    if [ -f "$CODEX_SRC_DIR/profiles/$CODEX_PROFILE.md" ]; then
      cp -f "$CODEX_SRC_DIR/profiles/$CODEX_PROFILE.md" "$CODEX_DST_DIR/rules/AGENTS.md"
      echo "[OK] Applied Codex profile: $CODEX_PROFILE -> $CODEX_DST_DIR/rules/AGENTS.md"
    fi
    if [ "$CODEX_INSTALLED" -eq 1 ]; then
      echo "[OK] Updated codex-cli-bridge -> $CODEX_DST_DIR (existing enabled/disabled state is preserved)"
    else
      echo "[OK] Installed codex-cli-bridge -> $CODEX_DST_DIR (disabled by default; enable it in Antigravity Customizations)"
    fi
  elif [ "$CODEX_INSTALLED" -eq 1 ]; then
    echo "[INFO] Kept existing codex-cli-bridge unchanged (pass --with-codex to update)."
  else
    echo "[INFO] Skipped optional codex-cli-bridge plugin (pass --with-codex to install)."
  fi
fi

echo ""
echo "Done. Open a new Antigravity conversation (and restart Antigravity if Powertools was freshly installed)."
