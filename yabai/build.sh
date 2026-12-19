#!/usr/bin/env bash
# Builds and installs yabai for macOS 27 (Golden Gate):
#   AhsanFazal's macOS 27 fork
#   + 0001: seven later fixes from upstream asmvik/yabai (listed in the README)
#   + 0002: two overshoot easings, ease_out_back and ease_out_back_soft
#
# Before running it, do the one-time setup in the README: partly disable SIP, set the
# arm64e boot-arg, and create the `yabai-cert` code-signing certificate.
#
# `make install-local` (from the fork) signs the binary with yabai-cert, refreshes the
# passwordless sudoers entry for --load-sa (asks for your password), loads the scripting
# addition and starts the service. Run this script again after every macOS update.
#
#   YABAI_SRC=~/somewhere ./build.sh    clone somewhere other than ~/dev/yabai

set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
FORK=https://github.com/AhsanFazal/yabai
BASE=ad8d5adfdc39c76399599ae79a264f2525f6ca5e
SRC=${YABAI_SRC:-$HOME/dev/yabai}

if [ ! -d "$SRC/.git" ]; then
  git clone "$FORK" "$SRC"
fi
cd "$SRC"

if [ -n "$(git status --porcelain --untracked-files=no)" ]; then
  echo "$SRC has local changes. Commit or stash them, or set YABAI_SRC to another folder."
  exit 1
fi

git fetch origin
git checkout --detach "$BASE"
git apply "$HERE"/patches/*.patch
make install-local

echo
echo "Installed $(yabai --version). The patched source stays in $SRC (detached at the fork base)."
