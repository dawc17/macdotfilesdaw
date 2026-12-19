#!/usr/bin/env bash
# Rebuild the workspace pills from yabai's current spaces.
# Runs at startup and on spaces_changed (yabai space_created / space_destroyed).

source "$HOME/.config/sketchybar/colors.sh"
PLUGINS="$HOME/.config/sketchybar/plugins"

spaces=$(yabai -m query --spaces 2>/dev/null | jq -r '.[].index')
[ -z "$spaces" ] && exit 0

args=(--remove '/space\..*/' --remove spaces)
for sid in $spaces; do
  args+=(--add space "space.$sid" left
         --set "space.$sid" space="$sid"
                            icon.drawing=off
                            label="$sid"
                            label.font="$FONT:Bold:12.0"
                            label.color=$SUBTEXT
                            label.align=center
                            label.padding_left=9
                            label.padding_right=9
                            background.color=$CONTAINER
                            background.height=22
                            background.corner_radius=11
                            padding_left=2
                            padding_right=2
                            script="$PLUGINS/space.sh"
                            click_script="yabai -m space --focus $sid"
         --move "space.$sid" before front_app)
done
args+=(--add bracket spaces '/space\..*/'
       --set spaces background.color=$SURFACE
                    background.height=30
                    background.corner_radius=15)

sketchybar "${args[@]}" >/dev/null 2>&1

# Draw the active/inactive state once. (Not `sketchybar --update`: that would re-run
# this script through spaces_watcher and loop forever.)
for sid in $spaces; do
  NAME="space.$sid" "$PLUGINS/space.sh"
done
