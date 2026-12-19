#!/usr/bin/env bash
# System monitor: CPU (summed over all cores) and memory in use, every 5 seconds.
# High values switch to the error color.

source "$HOME/.config/sketchybar/colors.sh"

ncpu=$(sysctl -n hw.logicalcpu)
cpu=$(ps -A -o %cpu= | awk -v n="$ncpu" '{s += $1} END {printf "%d", s / n}')
mem=$(memory_pressure 2>/dev/null | awk -F': ' '/free percentage/ {gsub("%", "", $2); printf "%d", 100 - $2}')

cpu_color=$TEXT; [ "${cpu:-0}" -ge 80 ] && cpu_color=$ERROR
mem_color=$TEXT; [ "${mem:-0}" -ge 85 ] && mem_color=$ERROR

sketchybar --set sysmon.cpu label="${cpu}%" icon.color=$cpu_color label.color=$cpu_color \
           --set sysmon.mem label="${mem}%" icon.color=$mem_color label.color=$mem_color
