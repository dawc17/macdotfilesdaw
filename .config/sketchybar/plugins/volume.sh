#!/usr/bin/env bash
# Volume icon, the popup slider, and opening/closing the control center popup.
#   cc.vol:     volume_change -> icon + slider, click -> toggle popup,
#               scroll -> change volume, leaving the bar -> close popup
#   cc.slider:  click/drag -> set volume

source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icons.sh"
PLUGINS="$HOME/.config/sketchybar/plugins"

render() { # volume 0-100
  local vol="$1" icon
  local muted
  muted=$(osascript -e 'output muted of (get volume settings)' 2>/dev/null)
  if [ "$muted" = "true" ] || [ "$vol" -eq 0 ]; then icon="$ICON_VOL_OFF"
  elif [ "$vol" -ge 66 ]; then icon="$ICON_VOL_HIGH"
  elif [ "$vol" -ge 33 ]; then icon="$ICON_VOL_MED"
  else icon="$ICON_VOL_LOW"; fi
  sketchybar --set cc.vol icon="$icon" \
             --set cc.slider icon="$icon" slider.percentage="$vol"
}

current() { osascript -e 'output volume of (get volume settings)' 2>/dev/null; }

case "$NAME:$SENDER" in
  cc.slider:mouse.clicked)
    osascript -e "set volume output volume $PERCENTAGE"
    ;;
  cc.vol:mouse.clicked)
    sketchybar --set cc.vol popup.drawing=toggle
    "$PLUGINS/cc_rows.sh"
    ;;
  cc.vol:mouse.scrolled)
    vol=$(( $(current) + SCROLL_DELTA * 2 ))
    [ $vol -lt 0 ] && vol=0
    [ $vol -gt 100 ] && vol=100
    osascript -e "set volume output volume $vol"
    ;;
  cc.vol:mouse.exited.global)
    sketchybar --set cc.vol popup.drawing=off
    ;;
  cc.vol:volume_change)
    render "$INFO"
    ;;
  *)
    vol=$(current)
    render "${vol:-0}"
    ;;
esac
