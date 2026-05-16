# Claude Code Statusline

A one-line, color-coded statusline for [Claude Code](https://docs.claude.com/en/docs/claude-code/overview) showing the model, context usage, git branch, rate limits, session time, and current folder.

## Preview

```
Opus 4.7 │ ████░░░░░░ 42% │  main │ 5h:67% │ 7d:15% │ 1h 12m │ scratch
```

Each segment is color-coded:

- **Model name** — magenta
- **Context bar** (10 blocks) — green <50%, yellow 50–79%, red ≥80%
- **Git branch** — green, with  icon. Only shown inside a git repo. Falls back to short SHA if HEAD is detached.
- **5h / 7d rate limits** — same color thresholds as context
- **Session duration** — dimmed, derived from the transcript file's birth time
- **Folder basename** — bold cyan
- Separators — dim `│`

## What it reads

The script consumes the [Claude Code statusline JSON payload](https://docs.claude.com/en/docs/claude-code/statusline) from stdin:

| Field | Used for |
|-------|----------|
| `.model.display_name` | Model label |
| `.context_window.used_percentage` | Progress bar + percent |
| `.workspace.current_dir` (fallback `.cwd`) | Git detection + folder name |
| `.rate_limits.five_hour.used_percentage` | 5h rate limit |
| `.rate_limits.seven_day.used_percentage` | 7d rate limit |
| `.transcript_path` | Session duration via file birth time |

## Install

### One-liner

```bash
git clone https://github.com/niklaskie/claude-code-statusline.git ~/.claude-code-statusline \
  && ~/.claude-code-statusline/install.sh
```

`install.sh` will:

1. Back up an existing `~/.claude/statusline.sh` to `~/.claude/statusline.sh.bak`
2. Symlink `statusline.sh` from this repo into `~/.claude/`
3. Merge the `statusLine` block into `~/.claude/settings.json` (does not overwrite other settings)
4. Print a sample render so you can verify

### Manual

```bash
# 1. Copy the script
curl -fsSL https://raw.githubusercontent.com/niklaskie/claude-code-statusline/main/statusline.sh \
  -o ~/.claude/statusline.sh && chmod +x ~/.claude/statusline.sh

# 2. Add to ~/.claude/settings.json
```

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline.sh"
  }
}
```

## Requirements

- `jq` — `brew install jq`
- macOS (uses BSD `stat -f` syntax for the transcript birth time). On Linux change `stat -f %B` to `stat -c %W` in `statusline.sh`.

## Customize

Open `statusline.sh` — everything is at the top:

- ANSI color escapes (`MAGENTA`, `GREEN`, …)
- `color_for_pct()` — color thresholds (defaults: 50 yellow, 80 red)
- Bar size — change `10` in `filled=$(( ctx_int / 10 ))` and the bar loops
- Segment order — adjust the `parts=()` array near the bottom

## License

MIT
