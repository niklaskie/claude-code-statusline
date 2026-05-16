#!/usr/bin/env bash
# Installs the Claude Code statusline into ~/.claude/.
# - Backs up any existing statusline.
# - Symlinks from this repo so `git pull` updates the statusline.
# - Merges the statusLine block into ~/.claude/settings.json (does not overwrite other settings).
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

if ! command -v jq >/dev/null 2>&1; then
  echo "✗ jq is required. Install with: brew install jq"
  exit 1
fi

mkdir -p "$CLAUDE_DIR"

# --- Statusline ---------------------------------------------------------------
if [ -e "$CLAUDE_DIR/statusline.sh" ] && [ ! -L "$CLAUDE_DIR/statusline.sh" ]; then
  cp "$CLAUDE_DIR/statusline.sh" "$CLAUDE_DIR/statusline.sh.bak"
  echo "→ Backed up existing statusline.sh to statusline.sh.bak"
fi
ln -sf "$REPO_DIR/statusline.sh" "$CLAUDE_DIR/statusline.sh"
chmod +x "$REPO_DIR/statusline.sh"
echo "✓ Linked statusline.sh"

# --- Settings merge -----------------------------------------------------------
SETTINGS="$CLAUDE_DIR/settings.json"
if [ ! -f "$SETTINGS" ]; then
  echo "{}" > "$SETTINGS"
fi

cp "$SETTINGS" "$SETTINGS.bak"
tmp=$(mktemp)
jq '. + {statusLine: {type: "command", command: "bash ~/.claude/statusline.sh"}}' \
  "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"
echo "✓ Merged statusLine into settings.json (backup at settings.json.bak)"

# --- Sample render ------------------------------------------------------------
echo
echo "Sample render:"
echo '{"model":{"display_name":"Opus 4.7"},"context_window":{"used_percentage":42},"workspace":{"current_dir":"'"$PWD"'"},"rate_limits":{"five_hour":{"used_percentage":67},"seven_day":{"used_percentage":15}},"transcript_path":""}' \
  | bash "$REPO_DIR/statusline.sh"
echo
echo "Done. Start a new Claude Code session to see the statusline."
