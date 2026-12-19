#!/usr/bin/env bash
# Keyboard layout indicator (DMS 2.2). Updates on macOS's input source change notification.

[ "$SENDER" = "input_change" ] && sleep 0.2   # let the preference catch up with the switch

id=$(defaults read com.apple.HIToolbox AppleCurrentKeyboardLayoutInputSourceID 2>/dev/null)
name="${id##*.}"

case "$name" in
  Norwegian*)            code="NO" ;;
  US|USExtended|ABC*)    code="US" ;;
  USInternational*)      code="US-I" ;;
  British*)              code="GB" ;;
  Polish*)               code="PL" ;;
  German*)               code="DE" ;;
  Swedish*)              code="SE" ;;
  Danish*)               code="DK" ;;
  Finnish*)              code="FI" ;;
  "")                    code="?" ;;
  *)                     code=$(tr '[:lower:]' '[:upper:]' <<<"${name:0:2}") ;;
esac

sketchybar --set "$NAME" label="$code"
