#!/usr/bin/env bash
# Wi-Fi icon: bright when connected, dimmed when on but not connected, crossed out when off.
# Click opens the control center popup.

source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icons.sh"
PLUGINS="$HOME/.config/sketchybar/plugins"

if [ "$SENDER" = "mouse.clicked" ]; then
  sketchybar --set cc.vol popup.drawing=toggle
  "$PLUGINS/cc_rows.sh"
  exit 0
fi

power=$(networksetup -getairportpower en0 | awk '{print $NF}')
if [ "$power" != "On" ]; then
  sketchybar --set cc.wifi icon="$ICON_WIFI_OFF" icon.color=$OUTLINE
elif [ -n "$(ipconfig getifaddr en0)" ]; then
  sketchybar --set cc.wifi icon="$ICON_WIFI" icon.color=$TEXT
else
  sketchybar --set cc.wifi icon="$ICON_WIFI" icon.color=$OUTLINE
fi
