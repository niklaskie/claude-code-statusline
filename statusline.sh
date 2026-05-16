#!/usr/bin/env bash
# Claude Code statusline: model | context bar | git | 5h | 7d | session | folder
# Reads the Claude Code JSON payload from stdin.
set -u

input=$(cat)

model=$(printf '%s' "$input"   | jq -r '.model.display_name // "Claude"')
ctx_pct=$(printf '%s' "$input" | jq -r '.context_window.used_percentage // 0')
cwd=$(printf '%s' "$input"     | jq -r '.workspace.current_dir // .cwd // "."')
five_h=$(printf '%s' "$input"  | jq -r '.rate_limits.five_hour.used_percentage // 0')
seven_d=$(printf '%s' "$input" | jq -r '.rate_limits.seven_day.used_percentage // 0')
transcript=$(printf '%s' "$input" | jq -r '.transcript_path // ""')

MAGENTA=$'\033[35m'
GREEN=$'\033[32m'
YELLOW=$'\033[33m'
RED=$'\033[31m'
CYAN_BOLD=$'\033[1;36m'
DIM=$'\033[2m'
RESET=$'\033[0m'

color_for_pct() {
  local p="${1%.*}"
  [ -z "$p" ] && p=0
  if   [ "$p" -ge 80 ]; then printf '%s' "$RED"
  elif [ "$p" -ge 50 ]; then printf '%s' "$YELLOW"
  else                       printf '%s' "$GREEN"
  fi
}

# Context bar (10 blocks)
ctx_int="${ctx_pct%.*}"; [ -z "$ctx_int" ] && ctx_int=0
filled=$(( ctx_int / 10 ))
[ "$filled" -gt 10 ] && filled=10
[ "$filled" -lt 0 ]  && filled=0
empty=$(( 10 - filled ))
bar=""
for ((i=0;i<filled;i++)); do bar+="█"; done
for ((i=0;i<empty;i++));  do bar+="░"; done
ctx_color=$(color_for_pct "$ctx_int")
ctx_part="${ctx_color}${bar} ${ctx_int}%${RESET}"

model_part="${MAGENTA}${model}${RESET}"

# Git branch (only inside a repo)
git_part=""
if [ -n "$cwd" ] && git -C "$cwd" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch=$(git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null)
  if [ -z "$branch" ]; then
    branch=$(git -C "$cwd" rev-parse --short HEAD 2>/dev/null || true)
  fi
  [ -n "$branch" ] && git_part="${GREEN} ${branch}${RESET}"
fi

# 5h / 7d rate limits
five_int="${five_h%.*}";   [ -z "$five_int" ]  && five_int=0
seven_int="${seven_d%.*}"; [ -z "$seven_int" ] && seven_int=0
five_color=$(color_for_pct "$five_int")
seven_color=$(color_for_pct "$seven_int")
five_part=$(printf "%s5h:%02d%%%s"  "$five_color"  "$five_int"  "$RESET")
seven_part=$(printf "%s7d:%02d%%%s" "$seven_color" "$seven_int" "$RESET")

# Session duration from transcript birth time
dur_part=""
if [ -n "$transcript" ] && [ -f "$transcript" ]; then
  birth=$(stat -f %B "$transcript" 2>/dev/null)
  if [ -z "$birth" ] || [ "$birth" = "0" ]; then
    birth=$(stat -f %c "$transcript" 2>/dev/null || echo "")
  fi
  if [ -n "$birth" ] && [ "$birth" -gt 0 ] 2>/dev/null; then
    now=$(date +%s)
    diff=$(( now - birth ))
    [ "$diff" -lt 0 ] && diff=0
    h=$(( diff / 3600 ))
    m=$(( (diff % 3600) / 60 ))
    if [ "$h" -gt 0 ]; then
      dur=$(printf "%dh %02dm" "$h" "$m")
    else
      dur="${m}m"
    fi
    dur_part="${DIM}${dur}${RESET}"
  fi
fi

# Folder basename (bold cyan)
base=$(basename "$cwd")
folder_part="${CYAN_BOLD}${base}${RESET}"

SEP="${DIM} │ ${RESET}"

parts=("$model_part" "$ctx_part")
[ -n "$git_part" ] && parts+=("$git_part")
parts+=("$five_part" "$seven_part")
[ -n "$dur_part" ] && parts+=("$dur_part")
parts+=("$folder_part")

line=""
for i in "${!parts[@]}"; do
  [ "$i" -gt 0 ] && line+="$SEP"
  line+="${parts[$i]}"
done

printf "%b\n" "$line"
