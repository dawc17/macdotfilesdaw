#!/usr/bin/env bash
# Control center popup rows: run an action, then refresh the rows and the bar icons.
#   cc_rows.sh               refresh only
#   cc_rows.sh next_output   switch to the next audio output
#   cc_rows.sh toggle_wifi   turn Wi-Fi on/off
#   cc_rows.sh toggle_bt     turn Bluetooth on/off

source "$HOME/.config/sketchybar/colors.sh"
source "$HOME/.config/sketchybar/icons.sh"
PLUGINS="$HOME/.config/sketchybar/plugins"

case "$1" in
  next_output)
    SwitchAudioSource -n >/dev/null 2>&1 ;;
  toggle_wifi)
    if [ "$(networksetup -getairportpower en0 | awk '{print $NF}')" = "On" ]; then
      networksetup -setairportpower en0 off
    else
      networksetup -setairportpower en0 on
    fi ;;
  toggle_bt)
    blueutil -p toggle ;;
esac

# Audio output
output=$(SwitchAudioSource -c 2>/dev/null)
out_icon="$ICON_SPEAKER"
grep -qiE 'airpods|headphone|buds|beats|headset' <<<"$output" && out_icon="$ICON_HEADPHONES"

# Wi-Fi
if [ "$(networksetup -getairportpower en0 | awk '{print $NF}')" = "On" ]; then
  wifi_label="Wi-Fi  ·  On";  wifi_color=$PRIMARY
else
  wifi_label="Wi-Fi  ·  Off"; wifi_color=$OUTLINE
fi

# Bluetooth
if [ "$(blueutil -p 2>/dev/null)" = "1" ]; then
  devices=$(blueutil --connected --format json 2>/dev/null | jq -r '[.[].name] | join(", ")')
  bt_label="Bluetooth  ·  On"; bt_color=$PRIMARY
  [ -n "$devices" ] && bt_label="Bluetooth  ·  $devices"
else
  bt_label="Bluetooth  ·  Off"; bt_color=$OUTLINE
fi

sketchybar --set cc.output   icon="$out_icon" label="$output" \
           --set cc.wifi_row label="$wifi_label" icon.color=$wifi_color \
           --set cc.bt_row   label="$bt_label"   icon.color=$bt_color \
                             label.max_chars=28

# Keep the bar icons in sync after a toggle.
NAME=cc.wifi SENDER=refresh "$PLUGINS/wifi.sh"
NAME=cc.bt   SENDER=refresh "$PLUGINS/bluetooth.sh"
