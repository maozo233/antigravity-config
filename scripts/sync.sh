#!/usr/bin/env sh
set -eu

INSTALL_POWERTOOLS=0
SKIP_POWERTOOLS=0
for arg in "$@"; do
  case "$arg" in
    --install-powertools) INSTALL_POWERTOOLS=1 ;;
    --skip-powertools) SKIP_POWERTOOLS=1 ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Usage: sh ./scripts/sync.sh [--install-powertools | --skip-powertools]" >&2
      exit 1
      ;;
  esac
done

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

# 2. Sync global subagents & remove deprecated agent files
for legacy in pro-planner.md claude-auditor.md high-auditor.md; do
  if [ -f "$AGENTS_DIR/$legacy" ]; then
    rm -f "$AGENTS_DIR/$legacy"
    echo "[CLEAN] Removed legacy agent: $legacy"
  fi
done

for agent_file in "$REPO_ROOT/agents"/*.md; do
  base="$(basename "$agent_file")"
  cp -f "$agent_file" "$AGENTS_DIR/$base"
  echo "[OK] Synced agent -> $AGENTS_DIR/$base"
done

# 3. Sync all global skills (recursively, including references/)
for skill_dir in "$REPO_ROOT/skills"/*; do
  [ -d "$skill_dir" ] || continue
  skill_name="$(basename "$skill_dir")"
  mkdir -p "$SKILLS_DIR/$skill_name"
  cp -R "$skill_dir/." "$SKILLS_DIR/$skill_name/"
  echo "[OK] Synced skill -> $SKILLS_DIR/$skill_name"
done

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

# 5. Sync Agy Powertools settings & custom.css
for cfg in settings.json custom.css; do
  if [ -f "$REPO_ROOT/powertools/$cfg" ]; then
    cp -f "$REPO_ROOT/powertools/$cfg" "$POWERTOOLS_DATA_DIR/$cfg"
    echo "[OK] Synced Powertools config -> $POWERTOOLS_DATA_DIR/$cfg"
  fi
done

echo ""
echo "Done. Open a new Antigravity conversation (and restart Antigravity if Powertools was freshly installed)."
