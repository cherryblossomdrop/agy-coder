#!/usr/bin/env sh
set -eu

REPO="${AGY_CODER_REPO:-cherryblossomdrop/agy-coder}"
REF="${AGY_CODER_REF:-main}"

GEMINI_ROOT="$HOME/.gemini"
PLUGINS_DIR="$GEMINI_ROOT/config/plugins"
TARGET_DIR="$PLUGINS_DIR/agy-coder"
BACKUP_DIR="$GEMINI_ROOT/backup-pre-plugin"

SCRIPT_DIR=""
if [ -n "${0:-}" ] && [ -f "$0" ]; then
  SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" 2>/dev/null && pwd || true)"
fi

TEMP_DIR=""
cleanup() {
  if [ -n "$TEMP_DIR" ] && [ -d "$TEMP_DIR" ]; then
    rm -rf "$TEMP_DIR"
  fi
}
trap cleanup EXIT INT TERM

if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/plugin.json" ]; then
  SOURCE_ROOT="$SCRIPT_DIR"
  echo "Installing agy-coder from local source: $SOURCE_ROOT"
else
  TEMP_DIR="$(mktemp -d)"
  ARCHIVE_PATH="$TEMP_DIR/agy-coder.tar.gz"
  ARCHIVE_URL="https://github.com/$REPO/archive/refs/heads/$REF.tar.gz"
  echo "Downloading agy-coder ($REPO@$REF)..."
  curl -fsSL "$ARCHIVE_URL" -o "$ARCHIVE_PATH"
  tar -xzf "$ARCHIVE_PATH" -C "$TEMP_DIR"

  MANIFEST_PATH="$(find "$TEMP_DIR" -maxdepth 3 -type f -name 'plugin.json' | head -n 1 || true)"
  if [ -z "$MANIFEST_PATH" ]; then
    echo "Error: downloaded archive does not contain plugin.json" >&2
    exit 1
  fi
  SOURCE_ROOT="$(dirname -- "$MANIFEST_PATH")"
fi

# Only migrate conflicting standalone coder.md; never touch GEMINI.md or rules/*.
if [ "${AGY_KEEP_LOOSE:-0}" != "1" ]; then
  LOOSE_CODER="$GEMINI_ROOT/config/agents/coder.md"
  if [ -f "$LOOSE_CODER" ]; then
    mkdir -p "$BACKUP_DIR/config/agents"
    cp "$LOOSE_CODER" "$BACKUP_DIR/config/agents/coder.md"
    rm -f "$LOOSE_CODER"
    echo "Backed up and removed conflicting standalone agent: config/agents/coder.md -> $BACKUP_DIR/config/agents/coder.md"
    if [ -z "$(ls -A "$GEMINI_ROOT/config/agents" 2>/dev/null || true)" ]; then
      rmdir "$GEMINI_ROOT/config/agents" 2>/dev/null || true
    fi
  fi
fi

mkdir -p "$PLUGINS_DIR"
rm -rf "$TARGET_DIR"
mkdir -p "$TARGET_DIR"

for file_name in plugin.json LICENSE README.md README.en.md install.ps1 install.sh uninstall.ps1 uninstall.sh; do
  if [ -f "$SOURCE_ROOT/$file_name" ]; then
    cp "$SOURCE_ROOT/$file_name" "$TARGET_DIR/$file_name"
  fi
done

for dir_name in assets agents rules skills; do
  if [ -d "$SOURCE_ROOT/$dir_name" ]; then
    cp -R "$SOURCE_ROOT/$dir_name" "$TARGET_DIR/$dir_name"
  fi
done

chmod +x "$TARGET_DIR/install.sh" "$TARGET_DIR/uninstall.sh" 2>/dev/null || true
echo "Installed agy-coder to $TARGET_DIR"

if command -v agy >/dev/null 2>&1; then
  echo "Validating plugin with agy CLI..."
  agy plugin validate "$TARGET_DIR" --strict
else
  echo "Note: 'agy' CLI not found on PATH; skipped strict CLI validation."
fi

echo "Done! Restart or open a new Antigravity turn to activate agy-coder."
