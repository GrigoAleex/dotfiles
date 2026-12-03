#!/bin/bash
input=$(cat)
model=$(echo "$input" | jq -r '.model.display_name // "?"')
effort=$(echo "$input" | jq -r '.effort.level // empty')
ctx=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
five=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
week=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')

RESET=$'\e[0m'; DIM=$'\e[2m'; BOLD=$'\e[1m'
CYAN=$'\e[36m'; MAGENTA=$'\e[35m'
GREEN=$'\e[32m'; YELLOW=$'\e[33m'; RED=$'\e[31m'
SEP="${DIM} │ ${RESET}"

# Percentage colored by level: green < 50, yellow < 80, red >= 80
pct() {
  local n
  n=$(printf '%.0f' "$1")
  local c=$GREEN
  [ "$n" -ge 50 ] && c=$YELLOW
  [ "$n" -ge 80 ] && c=$RED
  printf '%s%s%%%s' "$c" "$n" "$RESET"
}

out="${BOLD}${CYAN}${model}${RESET}"
[ -n "$effort" ] && out="$out${SEP}${DIM}effort${RESET} ${MAGENTA}${effort}${RESET}"
[ -n "$ctx" ] && out="$out${SEP}${DIM}chat${RESET} $(pct "$ctx")"
[ -n "$five" ] && out="$out${SEP}${DIM}5h${RESET} $(pct "$five")"
[ -n "$week" ] && out="$out${SEP}${DIM}7d${RESET} $(pct "$week")"
printf '%s\n' "$out"
