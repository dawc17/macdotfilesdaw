#!/usr/bin/env bash
# macOS appearance to match DMS Monochrome. Apps pick it up when they restart.

# Dark mode
osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to true'

# Graphite accent and highlight color
defaults write -g AppleAccentColor -int -1
defaults write -g AppleHighlightColor -string "0.847059 0.847059 0.862745 Graphite"

echo "  dark mode, Graphite accent"
