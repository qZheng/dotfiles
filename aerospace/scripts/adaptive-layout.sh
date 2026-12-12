#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
id=${AEROSPACE_WINDOW_ID:-}
[[ -n "$id" ]] || exit 0
# Identify the actual new window, not whichever workspace now has focus.
row=$(aerospace list-windows --all --format '%{window-id}%{tab}%{workspace}%{tab}%{window-layout}' | awk -F '\t' -v id="$id" '$1 == id {print; exit}')
[[ -n "$row" ]] || exit 0
IFS=$'\t' read -r _ ws layout <<< "$row"
[[ "$layout" != floating ]] || exit 0
count=$(aerospace list-windows --workspace "$ws" --format '%{window-layout}' | awk '$1 != "floating" && NF {n++} END {print n+0}')
if (( count >= 3 )); then
    aerospace flatten-workspace-tree --workspace "$ws"
    aerospace layout --workspace "$ws" --root h_accordion
fi
