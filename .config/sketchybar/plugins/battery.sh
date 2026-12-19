#!/usr/bin/env bash
# Battery level. Turns the error color at 15% or below when not charging.

source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icons.sh"

info=$(pmset -g batt)
pct=$(grep -Eo '[0-9]+%' <<<"$info" | head -1 | tr -d '%')
if [ -z "$pct" ]; then
  sketchybar --set "$NAME" drawing=off
  exit 0
fi

levels=("$ICON_BAT_0" "$ICON_BAT_10" "$ICON_BAT_20" "$ICON_BAT_30" "$ICON_BAT_40" "$ICON_BAT_50"
        "$ICON_BAT_60" "$ICON_BAT_70" "$ICON_BAT_80" "$ICON_BAT_90" "$ICON_BAT_100")
icon="${levels[$(( (pct + 5) / 10 ))]}"
color=$TEXT

if grep -q "AC Power" <<<"$info"; then
  icon="$ICON_BAT_CHARGING"
elif [ "$pct" -le 15 ]; then
  color=$ERROR
fi

sketchybar --set "$NAME" drawing=on icon="$icon" icon.color=$color label="${pct}%"
