#!/usr/bin/env sh
set -eu

GEMINI_ROOT="$HOME/.gemini"
TARGET_DIR="$GEMINI_ROOT/config/plugins/agy-coder"
BACKUP_CODER="$GEMINI_ROOT/backup-pre-plugin/config/agents/coder.md"

if [ -d "$TARGET_DIR" ]; then
  rm -rf "$TARGET_DIR"
  echo "Removed agy-coder plugin from $TARGET_DIR"
else
  echo "agy-coder plugin is not installed at $TARGET_DIR"
fi

if [ -f "$BACKUP_CODER" ]; then
  echo "Note: previous standalone coder.md backup is preserved at $BACKUP_CODER"
fi
