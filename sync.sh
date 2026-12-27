#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_FILE="$REPO_DIR/mcp_config.json"
TARGET_DIR="$HOME/.gemini/config"
TARGET_FILE="$TARGET_DIR/mcp_config.json"

if [ -d "$REPO_DIR/.git" ]; then
  git -C "$REPO_DIR" pull --ff-only
fi

mkdir -p "$TARGET_DIR"

if [ -e "$TARGET_FILE" ] && [ ! -L "$TARGET_FILE" ]; then
  BACKUP="$TARGET_FILE.bak.$(date +%Y%m%d-%H%M%S)"
  cp "$TARGET_FILE" "$BACKUP"
  echo "Backed up existing config to $BACKUP"
fi

ln -sfn "$SOURCE_FILE" "$TARGET_FILE"
echo "Symlinked $TARGET_FILE -> $SOURCE_FILE"
echo "Done! Restart or refresh Antigravity > MCP Servers to apply."
