#!/usr/bin/env sh
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(dirname -- "$SCRIPT_DIR")"
GEMINI_DIR="$HOME/.gemini"
CONFIG_DIR="$GEMINI_DIR/config"
AGENTS_DIR="$CONFIG_DIR/agents"
SKILLS_DIR="$CONFIG_DIR/skills"
POWERTOOLS_DATA_DIR="$GEMINI_DIR/antigravity/plugin_data/agy-powertools"
CODEX_DIR="$CONFIG_DIR/plugins/codex-cli-bridge"

# 1. Export GEMINI.md
if [ -f "$GEMINI_DIR/GEMINI.md" ]; then
  cp -f "$GEMINI_DIR/GEMINI.md" "$REPO_ROOT/GEMINI.md"
  echo "[EXPORT] GEMINI.md"
fi

# 2. Export managed global subagents
for agent_file in "$REPO_ROOT/agents"/*.md; do
  base="$(basename "$agent_file")"
  if [ -f "$AGENTS_DIR/$base" ]; then
    cp -f "$AGENTS_DIR/$base" "$agent_file"
    echo "[EXPORT] agents/$base"
  fi
done

# 3. Export managed global skills
for skill_dir in "$REPO_ROOT/skills"/*; do
  [ -d "$skill_dir" ] || continue
  name="$(basename "$skill_dir")"
  if [ -d "$SKILLS_DIR/$name" ]; then
    cp -R "$SKILLS_DIR/$name/." "$skill_dir/"
    echo "[EXPORT] skills/$name"
  fi
done

# 4. Export sanitized Agy Powertools config only (never caches/logs/credentials)
for cfg in settings.json custom.css; do
  if [ -f "$POWERTOOLS_DATA_DIR/$cfg" ]; then
    cp -f "$POWERTOOLS_DATA_DIR/$cfg" "$REPO_ROOT/powertools/$cfg"
    echo "[EXPORT] powertools/$cfg"
  fi
done

# 5. Export codex-cli-bridge plugin files if installed locally
if [ -f "$CODEX_DIR/plugin.json" ]; then
  mkdir -p "$REPO_ROOT/plugins/codex-cli-bridge"
  cp -R "$CODEX_DIR/." "$REPO_ROOT/plugins/codex-cli-bridge/"
  echo "[EXPORT] plugins/codex-cli-bridge"
fi

echo ""
echo "Export complete. Run 'git status' and 'git diff' in $REPO_ROOT to review before committing."
