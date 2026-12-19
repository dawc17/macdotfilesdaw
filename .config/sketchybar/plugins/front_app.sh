#!/usr/bin/env bash
# Name of the focused app.

if [ "$SENDER" = "front_app_switched" ]; then
  app="$INFO"
else
  export PATH="/opt/homebrew/bin:$PATH"
  app=$(yabai -m query --windows --window 2>/dev/null | jq -r '.app // empty')
fi

sketchybar --set "$NAME" label="$app"
