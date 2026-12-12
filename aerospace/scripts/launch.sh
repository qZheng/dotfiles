#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
unset AEROSPACE_WINDOW_ID AEROSPACE_WORKSPACE
case "${1:-}" in
    brave)
        # Keep existing Brave windows elsewhere; only create a window if P has none.
        if [[ $(aerospace list-windows --workspace P --app-bundle-id com.brave.Browser --count) == 0 ]]; then
            osascript -e 'tell application "Brave Browser" to make new window'
        fi
        ;;
    spotify)
        if [[ $(aerospace list-windows --workspace M --app-bundle-id com.spotify.client --count) == 0 ]]; then
            open -a Spotify
        fi
        ;;
    finder)
        osascript -e 'tell application "Finder"' -e 'make new Finder window' -e 'activate' -e 'end tell'
        ;;
    ghostty)
        if pgrep -x ghostty >/dev/null; then
            osascript -e 'tell application "Ghostty" to new window'
        else
            open -a Ghostty
        fi
        ;;
    *) exit 2 ;;
esac
