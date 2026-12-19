#!/usr/bin/env bash
# Keeps one `media-control stream` open and writes what's playing to a state file for
# the island ("title\tartist\tplaybackRate"), then pokes the island.
# Started by sketchybarrc. Polling `media-control get` instead keeps mediaremoted busy
# at about half a CPU core; one open stream costs nothing while idle.

source "$HOME/.config/sketchybar/colors.sh"
MEDIA="/tmp/sketchybar-media-$(id -un)"

media-control stream --no-artwork --no-diff --debounce=250 | while IFS= read -r line; do
  jq -r 'select(.type == "data") | (.payload // {})
         | [(.title // ""), (.artist // ""), (.playbackRate // 0 | tostring)] | @tsv' \
     <<<"$line" > "$MEDIA.tmp" 2>/dev/null && mv "$MEDIA.tmp" "$MEDIA"
  sketchybar --trigger island_update
done
