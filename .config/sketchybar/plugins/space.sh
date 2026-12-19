#!/usr/bin/env bash
# One workspace pill. The active one becomes a wider white pill, like DMS.
# SketchyBar sets $SELECTED for items of type "space".

source "$HOME/.config/sketchybar/colors.sh"

# $SELECTED is only set on space_change; on the first draw, ask yabai.
if [ -z "$SELECTED" ]; then
  focused=$(yabai -m query --spaces --space 2>/dev/null | jq -r '.index')
  [ "${NAME#space.}" = "$focused" ] && SELECTED=true || SELECTED=false
fi

if [ "$SELECTED" = "true" ]; then
  sketchybar --animate tanh 15 --set "$NAME" background.color=$PRIMARY \
                                             label.color=$PRIMARY_TEXT \
                                             label.padding_left=15 \
                                             label.padding_right=15
else
  sketchybar --animate tanh 15 --set "$NAME" background.color=$CONTAINER \
                                             label.color=$SUBTEXT \
                                             label.padding_left=9 \
                                             label.padding_right=9
fi
