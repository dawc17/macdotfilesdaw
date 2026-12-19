#!/usr/bin/env bash
# Sets up the rice on this Mac. Safe to run again.
#
#   ./install.sh            all steps below, in order
#   ./install.sh <step>...  only those steps
#
# Steps:
#   brew      install everything in the Brewfile
#   link      symlink .config/<app> into ~/.config (existing folders are backed up first)
#   fonts     make sure macOS has registered Inter and the Nerd Font symbols
#   defaults  macOS appearance (Graphite accent)
#   services  start SketchyBar, borders, skhd, and yabai if it's installed
#
# yabai itself is built separately: see yabai/build.sh and the README.

set -euo pipefail
cd "$(dirname "$0")"
REPO=$(pwd)
APPS=(yabai skhd sketchybar borders ghostty)

say() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

step_brew() {
  say "Homebrew packages"
  command -v brew >/dev/null || { echo "Install Homebrew first: https://brew.sh"; exit 1; }
  brew bundle --file "$REPO/Brewfile"
}

step_link() {
  say "Linking configs into ~/.config"
  mkdir -p "$HOME/.config"
  local stamp; stamp=$(date +%Y%m%d-%H%M%S)
  for app in "${APPS[@]}"; do
    local src="$REPO/.config/$app" dst="$HOME/.config/$app"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
      echo "  $app: already linked"
      continue
    fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then
      mv "$dst" "$dst.backup-$stamp"
      echo "  $app: moved the old one to ~/.config/$app.backup-$stamp"
    fi
    ln -s "$src" "$dst"
    echo "  $app: linked"
  done
}

step_fonts() {
  say "Fonts"
  # Homebrew copies the fonts into ~/Library/Fonts, but macOS doesn't always register
  # them, and then SketchyBar shows a fallback font and boxes instead of icons.
  local fonts=()
  while IFS= read -r f; do fonts+=("$f"); done < <(
    find "$HOME/Library/Fonts" -maxdepth 1 \( -name 'Inter*.otf' -o -name 'Inter*.ttf' \
      -o -name 'SymbolsNerdFont*.ttf' \) | sort)
  if [ ${#fonts[@]} -eq 0 ]; then
    echo "  no Inter or Symbols Nerd Font files in ~/Library/Fonts; run the brew step first"
    return
  fi
  swift "$REPO/macos/register-fonts.swift" "${fonts[@]}"
}

step_defaults() {
  say "macOS appearance"
  "$REPO/macos/defaults.sh"
}

step_services() {
  say "Services"
  brew services restart sketchybar
  brew services restart borders
  skhd --restart-service 2>/dev/null || skhd --start-service
  if command -v yabai >/dev/null; then
    yabai --restart-service 2>/dev/null || yabai --start-service
  else
    echo "  yabai isn't installed yet: see yabai/build.sh"
  fi
}

if [ $# -eq 0 ]; then
  set -- brew link fonts defaults services
fi
for step in "$@"; do
  case "$step" in
    brew|link|fonts|defaults|services) "step_$step" ;;
    *) echo "unknown step: $step (brew, link, fonts, defaults, services)"; exit 1 ;;
  esac
done

say "Done. The README lists the steps macOS makes you do by hand."
