#!/usr/bin/env sh
set -eu

INSTALL_POWERTOOLS=0
for arg in "$@"; do
  case "$arg" in
    --install-powertools) INSTALL_POWERTOOLS=1 ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Usage: sh ./scripts/sync.sh [--install-powertools]" >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(dirname -- "$SCRIPT_DIR")"
GEMINI_DIR="$HOME/.gemini"
CONFIG_DIR="$GEMINI_DIR/config"
AGENTS_DIR="$CONFIG_DIR/agents"
SAVE_SKILL_DIR="$CONFIG_DIR/skills/save"

mkdir -p "$GEMINI_DIR" "$AGENTS_DIR" "$SAVE_SKILL_DIR"

# 1. Sync global rules (GEMINI.md)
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

# 3. Sync /save skill
cp -f "$REPO_ROOT/skills/save/SKILL.md" "$SAVE_SKILL_DIR/SKILL.md"
echo "[OK] Synced skill -> $SAVE_SKILL_DIR/SKILL.md"

# 4. Optionally install/update Agy Powertools
if [ "$INSTALL_POWERTOOLS" -eq 1 ]; then
  TEMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TEMP_DIR"' EXIT INT TERM
  echo "[INFO] Cloning Agy Powertools into $TEMP_DIR ..."
  git clone --depth 1 https://github.com/WhiteBr1ck/agy-powertools.git "$TEMP_DIR"
  (cd "$TEMP_DIR" && sh ./install.sh)
  echo "[OK] Agy Powertools installed. Restart Antigravity if UI entry is not visible yet."
fi

echo ""
echo "Done. Open a new Antigravity conversation for updated rules and subagents to take effect."
