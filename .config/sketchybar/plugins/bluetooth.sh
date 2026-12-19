#!/usr/bin/env bash
# Bluetooth icon: off, on, or on with a device connected.
# Click opens the control center popup.

source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icons.sh"
PLUGINS="$HOME/.config/sketchybar/plugins"

if [ "$SENDER" = "mouse.clicked" ]; then
  sketchybar --set cc.vol popup.drawing=toggle
  "$PLUGINS/cc_rows.sh"
  exit 0
fi

if [ "$(blueutil -p 2>/dev/null)" != "1" ]; then
  sketchybar --set cc.bt icon="$ICON_BT_OFF" icon.color=$OUTLINE
elif [ "$(blueutil --connected --format json 2>/dev/null | jq 'length')" -gt 0 ] 2>/dev/null; then
  sketchybar --set cc.bt icon="$ICON_BT_CONNECTED" icon.color=$TEXT
else
  sketchybar --set cc.bt icon="$ICON_BT" icon.color=$TEXT
fi
