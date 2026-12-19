#!/usr/bin/env bash
# The island, left of the notch. Shows, in order of priority:
#   1. a live activity set with the `island` command (like DMS islandActivity)
#   2. what's playing (media-control), dimmed when paused
#   otherwise it hides.
# Click: clears the live activity, or toggles play/pause.
# Hover: scrolls a long title. (Scrolling all the time costs ~9% of a CPU core.)
# No polling: media_stream.sh and bin/island send island_update when something changes,
# and bin/island schedules one more for when its activity expires.

source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icons.sh"
STATE="/tmp/sketchybar-island-$(id -un)"   # live activity, written by bin/island
MEDIA="/tmp/sketchybar-media-$(id -un)"    # now playing, written by media_stream.sh

LAST="/tmp/sketchybar-island-last-$(id -un)"  # what's drawn now; skip redraws that change nothing

show() { # icon, label, color
  local key="$1|$2|$3"
  [ "$(cat "$LAST" 2>/dev/null)" = "$key" ] && return
  printf '%s' "$key" > "$LAST"
  sketchybar --animate tanh 15 --set island drawing=on icon="$1" label="$2" \
                                            icon.color="$3" label.color="$3"
}

hide() {
  [ "$(cat "$LAST" 2>/dev/null)" = "hidden" ] && return
  printf 'hidden' > "$LAST"
  sketchybar --set island drawing=off
}

case "$SENDER" in
  mouse.entered)
    sketchybar --set island scroll_texts=on
    exit 0 ;;
  mouse.exited)
    # Turning scrolling off freezes the text mid-scroll; re-set the label to start over.
    label=$(sketchybar --query island | jq -r '.label.value')
    sketchybar --set island scroll_texts=off label=""
    sketchybar --set island label="$label"
    exit 0 ;;
esac

if [ "$SENDER" = "mouse.clicked" ]; then
  if [ -f "$STATE" ]; then
    rm -f "$STATE"
  else
    media-control toggle-play-pause >/dev/null 2>&1   # the stream reports the new state
    exit 0
  fi
fi

# 1. Live activity: "<expires epoch, 0 = never>\t<icon>\t<text>"
if [ -f "$STATE" ]; then
  IFS=$'\t' read -r expires icon text < "$STATE"
  if [ "$expires" = 0 ] || [ "$(date +%s)" -lt "$expires" ]; then
    show "$icon" "$text" "$PRIMARY"
    exit 0
  fi
  rm -f "$STATE"
fi

# 2. Now playing
title="" artist="" rate=0
[ -f "$MEDIA" ] && IFS=$'\t' read -r title artist rate < "$MEDIA"
if [ -n "$title" ]; then
  label="$title"
  [ -n "$artist" ] && label="$title — $artist"
  if [ "$rate" != "0" ]; then
    show "$ICON_MUSIC" "$label" "$TEXT"
  else
    show "$ICON_PAUSE" "$label" "$OUTLINE"
  fi
  exit 0
fi

hide
