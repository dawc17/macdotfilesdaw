#!/usr/bin/env bash
# DMS "Monochrome" (dark) palette, taken from dux-shell quickshell/Common/StockThemes.js.
# SketchyBar colors are 0xAARRGGBB.

export BG=0xff131315              # background
export SURFACE=0xff2a2a2a         # surface             (pills)
export CONTAINER=0xff353535       # surfaceContainer    (inactive workspace)
export CONTAINER_HIGH=0xff424242  # surfaceContainerHigh
export VARIANT=0xff474648         # surfaceVariant      (popup border, slider track)
export TEXT=0xffe4e2e3            # surfaceText
export SUBTEXT=0xffc4c6d0         # secondary
export OUTLINE=0xff929092         # outline             (dimmed / off states)
export PRIMARY=0xffffffff         # primary             (active workspace, highlights)
export PRIMARY_TEXT=0xff2b303c    # primaryText         (text on primary)
export ERROR=0xffffb4ab           # error
export TRANSPARENT=0x00000000

export FONT="Inter"
export ICON_FONT="Symbols Nerd Font"
export MONO_FONT="Menlo"

# SketchyBar runs from launchd; make sure Homebrew tools are found.
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
