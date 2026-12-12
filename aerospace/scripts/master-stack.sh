#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
unset AEROSPACE_WINDOW_ID AEROSPACE_WORKSPACE
ws=$(aerospace list-workspaces --focused)
focused=$(aerospace list-windows --focused --format '%{window-id}' 2>/dev/null || true)
aerospace flatten-workspace-tree --workspace "$ws"
aerospace layout --workspace "$ws" --root h_tiles
# Traverse actual tree order using DFS, rather than assuming list-windows order.
aerospace focus --dfs-index 0
ids=()
while :; do
    id=$(aerospace list-windows --focused --format '%{window-id}')
    [[ "$(aerospace list-windows --focused --format '%{window-layout}')" != floating ]] || break
    ids+=("$id")
    aerospace focus --ignore-floating --boundaries-action fail dfs-next || break
done
# Keep leftmost tile as master; combine the others from right to left.
if (( ${#ids[@]} >= 3 )); then
    for (( i=${#ids[@]}-2; i>=1; i-- )); do
        aerospace join-with --window-id "${ids[i]}" right
    done
    if [[ ${1:-} == accordion ]]; then
        aerospace layout --window-id "${ids[1]}" v_accordion
    fi
fi
aerospace balance-sizes
if [[ -n "$focused" ]]; then aerospace focus --window-id "$focused" || true; fi
