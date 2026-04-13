#!/usr/bin/env bash
# Claude Code statusLine command
# Line 1: path (blue) + git branch with dirty marker (like fish)
# Line 2: model + effort + context usage
# Line 3: rate limits with color based on usage %

input=$(cat)
cwd=$(echo "$input" | jq -r '.workspace.current_dir')
model=$(echo "$input" | jq -r '.model.display_name')
effort=$(echo "$input" | jq -r '.model.effort // empty')
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

# Colors
BLUE='\e[34m'
RESET='\e[0m'
YELLOW='\e[33m'
ORANGE='\e[38;5;208m'
RED='\e[31m'

# Abbreviate path like fish (replace $HOME with ~)
home="$HOME"
if [[ "$cwd" == "$home" ]]; then
    short_path="~"
elif [[ "$cwd" == "$home/"* ]]; then
    short_path="~/${cwd#$home/}"
else
    short_path="$cwd"
fi

# Git branch + dirty/push/pull status (like fish)
git_info=""
if git -C "$cwd" rev-parse --is-inside-work-tree --no-optional-locks >/dev/null 2>&1; then
    branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null \
        || git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
    if [ -n "$branch" ]; then
        dirty=""
        if ! git -C "$cwd" --no-optional-locks diff --quiet 2>/dev/null \
            || ! git -C "$cwd" --no-optional-locks diff --cached --quiet 2>/dev/null; then
            dirty="*"
        fi
        sync=""
        ahead=$(git -C "$cwd" --no-optional-locks rev-list --count "@{u}..HEAD" 2>/dev/null)
        behind=$(git -C "$cwd" --no-optional-locks rev-list --count "HEAD..@{u}" 2>/dev/null)
        [ -n "$ahead" ] && [ "$ahead" -gt 0 ] 2>/dev/null && sync="${sync}↑${ahead}"
        [ -n "$behind" ] && [ "$behind" -gt 0 ] 2>/dev/null && sync="${sync}↓${behind}"
        [ -n "$sync" ] && sync=" ${sync}"
        git_info=" ${branch}${dirty}${sync}"
    fi
fi

# Format time until reset
format_reset() {
    local resets_at=$1
    local now
    now=$(date +%s)
    local diff=$(( resets_at - now ))
    if [ "$diff" -le 0 ]; then
        echo "0m"
        return
    fi
    local hours=$(( diff / 3600 ))
    local minutes=$(( (diff % 3600) / 60 ))
    if [ "$hours" -ge 24 ]; then
        local days=$(( hours / 24 ))
        local rem=$(( hours % 24 ))
        echo "${days}d ${rem}h"
    elif [ "$hours" -gt 0 ]; then
        echo "${hours}h ${minutes}m"
    else
        echo "${minutes}m"
    fi
}

# Color based on usage percentage
usage_color() {
    local pct
    pct=$(printf '%.0f' "$1")
    if [ "$pct" -ge 90 ]; then
        echo "$RED"
    elif [ "$pct" -ge 75 ]; then
        echo "$ORANGE"
    elif [ "$pct" -ge 50 ]; then
        echo "$YELLOW"
    else
        echo ""
    fi
}

# --- Line 1: path + git ---
printf "${BLUE}%s${RESET}%s\n" "$short_path" "$git_info"

# --- Line 2: model + effort + context ---
line2="$model"
[ -n "$effort" ] && line2="${line2} [${effort}]"
if [ -n "$used" ]; then
    used_int=$(printf '%.0f' "$used")
    ctx_color=$(usage_color "$used")
    line2="${line2} · ctx: ${ctx_color}${used_int}%${RESET}"
fi
printf "%b\n" "$line2"

# --- Line 3: rate limits ---
five_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
five_reset=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
week_pct=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
week_reset=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')

if [ -n "$five_pct" ] || [ -n "$week_pct" ]; then
    parts=""
    if [ -n "$five_pct" ]; then
        five_int=$(printf '%.0f' "$five_pct")
        five_color=$(usage_color "$five_pct")
        five_time=""
        [ -n "$five_reset" ] && five_time=" - resets in $(format_reset "$five_reset")"
        parts="${parts}5h: ${five_color}${five_int}%${RESET}${five_time}"
    fi
    if [ -n "$week_pct" ]; then
        week_int=$(printf '%.0f' "$week_pct")
        week_color=$(usage_color "$week_pct")
        week_time=""
        [ -n "$week_reset" ] && week_time=" - resets in $(format_reset "$week_reset")"
        [ -n "$parts" ] && parts="${parts} · "
        parts="${parts}7d: ${week_color}${week_int}%${RESET}${week_time}"
    fi
    printf "%b\n" "$parts"
fi
