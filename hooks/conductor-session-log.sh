#!/bin/sh
# SessionEnd hook for the conductor skill: appends one line per session to .conductor/progress.md.
# Opt-in: does nothing unless the project has a .conductor/ folder and is a git repo.
cwd=$(python3 -c 'import json,sys;print(json.load(sys.stdin).get("cwd",""))' 2>/dev/null)
[ -n "$cwd" ] || cwd=$PWD
cd "$cwd" 2>/dev/null && [ -d .conductor ] && git rev-parse --git-dir >/dev/null 2>&1 || exit 0
head=$(git rev-parse --short HEAD 2>/dev/null) || exit 0
st="$(git rev-parse --git-dir)/conductor"
last=$(cat "$st-last-head" 2>/dev/null)
files=$( { [ -n "$last" ] && git diff --name-only "$last" HEAD 2>/dev/null; git status --porcelain | cut -c4-; } | grep -v '^\.conductor/' | sort -u)
state="$head $(git status --porcelain -- . ':!.conductor' | cksum)"
[ "$state" = "$(cat "$st-last-state" 2>/dev/null)" ] && exit 0
[ -z "$files" ] && exit 0
n=$(printf '%s\n' "$files" | grep -c .)
list=$(printf '%s\n' "$files" | head -8 | paste -sd, -)
[ "$n" -gt 8 ] && list="$list, +$((n-8)) more"
commits=$([ -n "$last" ] && git log --format=%s "$last..HEAD" 2>/dev/null | head -3 | paste -sd';' -)
printf -- '- %s · %s @%s · %s files: %s%s\n' "$(date +%F)" "$(git branch --show-current)" "$head" "$n" "$list" "${commits:+ · $commits}" >> .conductor/progress.md
echo "$head" > "$st-last-head"
echo "$state" > "$st-last-state"
