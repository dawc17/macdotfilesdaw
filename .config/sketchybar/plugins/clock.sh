#!/usr/bin/env bash
# Clock. Click shows this month's calendar in a popup; leaving the bar closes it.

source "$HOME/.config/sketchybar/colors.sh"

case "$SENDER" in
  mouse.clicked)
    if [ "$(sketchybar --query clock | jq -r '.popup.drawing')" = "on" ]; then
      sketchybar --set clock popup.drawing=off
      exit 0
    fi
    args=(--remove '/clock\.cal\..*/')
    args+=(--add item clock.cal.header popup.clock
           --set clock.cal.header label="$(date '+%A %-d %B %Y')"
                                  label.font="$FONT:Bold:13.0"
                                  label.padding_left=14 label.padding_right=14
                                  icon.drawing=off background.height=32)
    # Monday-first month grid; the current week is highlighted.
    today=$(date +%-d)
    i=0
    while IFS= read -r line; do
      i=$((i + 1))
      [ $i -eq 1 ] && continue                        # month title, already in the header
      [ -z "${line// /}" ] && continue
      color=$SUBTEXT
      if [ $i -eq 2 ]; then
        color=$OUTLINE                                # weekday names
      elif grep -qw "$today" <<<"$line"; then
        color=$PRIMARY
      fi
      args+=(--add item "clock.cal.$i" popup.clock
             --set "clock.cal.$i" label="$line"
                                  label.font="$MONO_FONT:Regular:12.0"
                                  label.color=$color
                                  label.padding_left=14 label.padding_right=14
                                  icon.drawing=off background.height=20)
    done < <(python3 -c 'import calendar, datetime; d = datetime.date.today(); print(calendar.TextCalendar(0).formatmonth(d.year, d.month))')
    sketchybar "${args[@]}" --set clock popup.drawing=on >/dev/null 2>&1
    ;;
  mouse.exited.global)
    sketchybar --set clock popup.drawing=off
    ;;
  *)
    sketchybar --set clock label="$(date '+%a %-d %b  %H:%M')"
    ;;
esac
