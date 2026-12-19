# macdotfilesdaw

My macOS rice: tiling, a DMS-style top bar with a live island, and the
[Dux Modular Shell](https://github.com/duxlabs-dev/dux-shell) **Monochrome** theme carried over from
my Linux setup ([hyprdotfilesdaw](https://github.com/dawc17/hyprdotfilesdaw)).

Built for **macOS 27 (Golden Gate)** on Apple Silicon. Tested on a 14-inch MacBook Pro, so the
layout works around the notch.

![The desktop: SketchyBar along the top with workspaces, the island and the control center, and widgets below](assets/screenshot.webp)

## What's in it

| Hyprland / DMS | macOS | Config |
| --- | --- | --- |
| Tiling, Hyprland-style animations | [yabai](https://github.com/asmvik/yabai), built from a macOS 27 fork with two overshoot easings added | [`.config/yabai`](.config/yabai), [`yabai/`](yabai) |
| Keybinds | [skhd](https://github.com/asmvik/skhd) | [`.config/skhd`](.config/skhd) |
| DMS bar | [SketchyBar](https://github.com/FelixKratz/SketchyBar) | [`.config/sketchybar`](.config/sketchybar) |
| Window borders | [JankyBorders](https://github.com/FelixKratz/JankyBorders) | [`.config/borders`](.config/borders) |
| Terminal | [Ghostty](https://ghostty.org) with a `dms-monochrome` theme | [`.config/ghostty`](.config/ghostty) |
| Launcher, clipboard history | [Raycast](https://www.raycast.com) | set up in the app |
| DMS notepad | Notes as a yabai scratchpad | `yabairc`, `skhdrc` |
| Monochrome accent | Dark mode + Graphite accent | [`macos/defaults.sh`](macos/defaults.sh) |

### The bar

```
[launcher] [1 2 3 4 5] App name      [island] ▮notch▮      [CPU RAM] [NO] [wifi bt vol] [battery] [date time]
```

- **Launcher** opens Raycast.
- **Workspaces** are yabai spaces. The active one is a white pill, like DMS. They update when spaces
  are created or destroyed.
- **Island** (left of the notch, where a 14-inch screen has room) shows a live activity if one is set,
  otherwise what's playing, dimmed when paused. Click to play/pause or clear the activity, hover to
  scroll a long title. It listens to one `media-control stream` instead of polling, which would keep
  macOS's media service at half a CPU core.
- **System monitor**: CPU and memory, red when high. Click for Activity Monitor.
- **Keyboard layout** badge.
- **Control center**: Wi-Fi, Bluetooth and volume. Click any of them for a popup with a volume slider,
  audio output switching, Wi-Fi and Bluetooth toggles, and Settings. Scroll on the volume icon to
  change the volume.
- **Battery**, and a **clock** that opens a Monday-first calendar with the current week highlighted.

### Live activities

`island` shows a message in the island, the macOS take on DMS live activities:

```bash
island "Building…"                 # 8 seconds
island -t 30 "Deploying to test"   # 30 seconds
island -t 0 -i busy "Syncing"      # until cleared
island -i done "Tests passed"      # icons: done, busy, info, music, note, or any glyph
island -c                          # clear

npm test && island -i done "Tests passed" || island "Tests failed"
```

It lives in `.config/sketchybar/bin`. Put that on your `PATH` (see the last section).

## Palette

DMS Monochrome, from dux-shell's stock themes:

| Role | Color | Used for |
| --- | --- | --- |
| background | `#131315` | bar, terminal background |
| surface | `#2a2a2a` | |
| surfaceContainer | `#353535` | pills |
| surfaceContainerHigh | `#424242` | popups, terminal selection |
| surfaceVariant | `#474648` | inactive window border |
| surfaceText | `#e4e2e3` | text, active window border |
| secondary | `#c4c6d0` | dimmer text |
| outline | `#929092` | paused media, calendar weekdays |
| primary | `#ffffff` | active workspace, current week |
| primaryText | `#2b303c` | text on primary |
| error | `#ffb4ab` | high CPU/memory, low battery |

The terminal's ANSI colors are muted tints of these rather than pure gray, so diffs and errors stay
readable.

## Install

### 1. Everything except yabai

```bash
git clone https://github.com/dawc17/macdotfilesdaw ~/dev/macdotfilesdaw
cd ~/dev/macdotfilesdaw
./install.sh
```

`install.sh` runs these steps. You can also run them one at a time, e.g. `./install.sh link`.

| Step | What it does |
| --- | --- |
| `brew` | Installs the [Brewfile](Brewfile): skhd, SketchyBar, borders, media-control, blueutil, switchaudio-osx, jq, Ghostty, Raycast, Inter and Symbols Nerd Font |
| `link` | Symlinks each folder in `.config/` into `~/.config`, backing up anything already there |
| `fonts` | Registers Inter and the Nerd Font symbols with macOS. Homebrew copies them into `~/Library/Fonts`, but macOS 27 doesn't always pick them up, and then the bar shows a fallback font and boxes instead of icons |
| `defaults` | Dark mode and the Graphite accent |
| `services` | Starts SketchyBar, borders, skhd, and yabai once it's built |

### 2. yabai

The scripting addition (space switching, window opacity, scratchpads) needs SIP partly disabled.
Read [what that means](https://github.com/asmvik/yabai/wiki/Disabling-System-Integrity-Protection)
first. Tiling works without it.

One-time setup:

1. **SIP.** Start in Recovery (hold the power button), open Terminal and run
   `csrutil enable --without fs --without debug --without nvram`, then restart.
2. **Boot argument** for the arm64e scripting addition:
   `sudo nvram boot-args=-arm64e_preview_abi`, then restart.
3. **Code-signing certificate**, so permissions survive rebuilds. In Keychain Access, choose
   Keychain Access → Certificate Assistant → Create a Certificate. Name it `yabai-cert`, set Identity
   Type to *Self-Signed Root* and Certificate Type to *Code Signing*, and keep it in the **login**
   keychain.

Then build and install:

```bash
./yabai/build.sh
```

It clones [AhsanFazal's macOS 27 fork](https://github.com/AhsanFazal/yabai) to `~/dev/yabai`,
checks out the commit these patches were made against, applies [`yabai/patches`](yabai/patches) and
runs `make install-local`. That signs the binary, refreshes the passwordless sudoers entry for
`--load-sa` (it asks for your password), loads the scripting addition and starts the service.
**Run it again after every macOS update.**

The patches:

- **0001**: seven later fixes from upstream asmvik/yabai: mission control detection on macOS 27
  (#2851, #2856), applying the Tahoe fixes to Golden Gate, a black desktop when switching spaces
  quickly (#2823), synthesized focus events (#2816, #1355), and three small memory leaks.
- **0002**: two easings with Hyprland-style overshoot: `ease_out_back` (about 10%) and
  `ease_out_back_soft` (about 5%, the one `yabairc` uses at 0.25 s).

Finally, give yabai and skhd **Accessibility** permission, and yabai **Screen Recording** permission
(needed for animations):

```bash
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
open "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"
```

### 3. By hand

macOS doesn't let a script do these:

- **Hide the menu bar**: System Settings → Menu Bar → Automatically hide and show the menu bar →
  **Always**. The bar sits where the menu bar is, and yabai leaves 37 pt for it.
- **Bluetooth permission for SketchyBar**: allow it when asked, or add `/opt/homebrew/bin/sketchybar`
  under Privacy & Security → Bluetooth. Until then the Bluetooth icon shows off.
- **Raycast**: let it take ⌘Space from Spotlight, turn on Clipboard History, and pick the dark theme.
- **Icons and wallpaper**: Appearance → icon style **Tinted** with a gray tint, and a dark or
  black-and-white wallpaper.
- **`island` on your PATH**: add this to `~/.zshrc`:

  ```bash
  export PATH="$HOME/.config/sketchybar/bin:$PATH"
  ```

## Keybindings

The keyboard layout is Norwegian, where Option + 7/8/9 types `| [ ] { }`, so no binding uses Option +
a number.

| Keys | Action |
| --- | --- |
| ⌥ H J K L | Focus window left / down / up / right |
| ⇧⌥ H J K L | Swap with the neighbor |
| ⌃⌥ H J K L | Move into the neighbor's split |
| ⌃⌥ F | Zoom (fullscreen within the layout) |
| ⌃⌥ T | Float / tile, centered |
| ⌃⌥ R | Rotate the layout 90° |
| ⌃⌥ E | Balance window sizes |
| ⌃ 1–9 | Go to space |
| ⇧⌃ 1–9 | Send window to space and follow |
| ⌃⌥ N / W | New space / close space |
| ⌃⌥ S | Show / hide the Notes scratchpad |
| ⌥ + drag | Move a window (left button) or resize it (right button). Dropping a window on another swaps them |

## Reloading after an edit

| Config | Reload |
| --- | --- |
| yabai | `yabai --restart-service` |
| skhd | `skhd --reload` |
| SketchyBar | `sketchybar --reload` |
| borders | `brew services restart borders` |
| Ghostty | ⇧⌘, |

## Credits

- [yabai](https://github.com/asmvik/yabai) and [skhd](https://github.com/asmvik/skhd) by asmvik, and
  [AhsanFazal's fork](https://github.com/AhsanFazal/yabai) for macOS 27
- [SketchyBar](https://github.com/FelixKratz/SketchyBar) and
  [JankyBorders](https://github.com/FelixKratz/JankyBorders) by FelixKratz
- [media-control](https://github.com/ungive/media-control) by ungive
- [Dux Modular Shell](https://github.com/duxlabs-dev/dux-shell) for the Monochrome palette and the
  bar design this imitates
- [Inter](https://rsms.me/inter/) and [Nerd Fonts](https://www.nerdfonts.com)
