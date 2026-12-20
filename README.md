# comet-themes

A touch-first Hyprland desktop for the **Mecha Comet** (i.MX8MP, 1080×1240 DSI
screen), with an "Arc Reactor" look: red, gold and cyan on dark gunmetal.

![wallpaper](assets/arc-wallpaper.png)

What you get:

- **Hyprland** as the boot session. If it ever fails, the stock Mechanix session starts instead.
- **Touch gestures** through the [hyprgrass](https://github.com/horriblename/hyprgrass) plugin.
- An **on-screen keyboard** ([wvkbd](https://github.com/jjsullivan5196/wvkbd)). While it's open, tiled windows shrink to make room for it.
- An **app drawer** (wofi), a **status bar** (waybar), the **Arc Terminal** (foot + fastfetch) and a HUD wallpaper.
- **Display scale 1.33**, so text stays readable on the small screen.

## Requirements

- Mecha Comet running Fedora (Mechanix OS image), aarch64
- Network access (packages come from Fedora and the `sdegler/hyprland` COPR)
- A user with `sudo`

Tested with Hyprland 0.57.2, waybar 0.16, wofi 1.5.3, foot 1.28 on Fedora 45.

## Install

On the Comet:

```sh
git clone https://github.com/dhruveshb-mecha/comet-themes.git
cd comet-themes
./install.sh
comet-session hyprland     # switch the screen to Hyprland now
```

`install.sh` does the following:

1. Enables the `sdegler/hyprland` COPR and installs Hyprland, waybar, wofi, foot, swaybg, fastfetch, the portals, fonts and the build tools.
2. Builds **hyprgrass** and **wvkbd** at pinned commits in `~/.cache/comet-themes/src`. It installs them to `~/.local/lib/hyprgrass/` and `~/.local/bin/`.
3. Copies everything under `dotfiles/` into `$HOME`. Any file it replaces is kept once as `<file>.pre-comet`.
4. Creates `~/.config/hypr/hyprland.lua` from Hyprland's stock config if it is missing, and adds `require("comet")` to it.
5. Generates the wallpaper. If Pillow is missing, it copies `assets/arc-wallpaper.png` instead.
6. Points greetd's `initial_session` at `~/.local/bin/comet-session-start`, so Hyprland starts on boot.

Options:

| Option | Effect |
| --- | --- |
| `--no-packages` | skip `dnf` |
| `--no-build` | skip building hyprgrass and wvkbd |
| `--no-greetd` | leave the login manager alone |

The script is safe to run again after pulling changes.

## Switching sessions

```sh
comet-session hyprland            # switch to Hyprland now (one time)
comet-session mechanix            # switch to Mechanix now (one time)
comet-session default mechanix    # what starts on boot (hyprland | mechanix)
comet-session status
```

`./uninstall.sh` makes Mechanix the boot session again.

## Gestures

| Gesture | Action |
| --- | --- |
| Swipe up from the bottom edge | open / close the app drawer |
| Swipe down from the top edge | show / hide the keyboard |
| Swipe in from the right edge | close the window |
| Swipe in from the left edge | toggle fullscreen |
| 3-finger swipe left / right | switch workspace |
| 3-finger tap | float / tile the window |
| 2-finger long press | drag the window |

The bar also has buttons for the drawer, the keyboard and closing a window.
Tap a workspace (I / II / III) to switch to it.

To turn gestures off, create `~/.config/hypr/no-hyprgrass`, then restart Hyprland.

## Layout

```
install.sh / uninstall.sh
dotfiles/                     mirrors $HOME
  .config/hypr/comet.lua      theme, monitor scale, gestures, autostart
  .config/hypr/bin/           launcher.sh (drawer), osk.sh (keyboard)
  .config/waybar/             bar
  .config/wofi/               app drawer
  .config/foot/foot.ini       terminal colours and font
  .config/fastfetch/          Arc Terminal banner
  .config/systemd/user/       hyprland-session.target (starts portals etc.)
  .config/xdg-desktop-portal/ portal preferences
  .local/share/applications/  Arc Terminal entry; hides entries that don't work here
session/
  comet-session-start         greetd entry point, falls back to Mechanix
  comet-session               switch / set the default session
tools/
  make_wallpaper.py           draws assets/arc-wallpaper.png
  fakeswipe.py                simulated touch input for testing gestures
assets/arc-wallpaper.png
```

## Customising

- **Scale**: `scale` in `hl.monitor(...)` in `comet.lua`. The scale must divide the screen into whole logical pixels. `1.333333`, `1.25` and `1.6` work. `1.5` is rounded to `1.6` automatically.
- **Colours**: the palette is listed at the top of `comet.lua`. It is repeated in `waybar/style.css`, `wofi/style.css`, `foot.ini` and the keyboard flags in `osk.sh`.
- **Keyboard size**: `-L` / `-H` (portrait and landscape height) in `osk.sh`.
- **Wallpaper**: edit `tools/make_wallpaper.py`, then run it with `~/.config/hypr/arc-wallpaper.png` as the output path.

Reload Hyprland after editing: `hyprctl reload`. To restart the whole session, run `comet-session hyprland`.

## Hardware notes

- The GPU is a Vivante GC7000 (etnaviv driver, OpenGL ES 3.0). Hyprland renders on the GPU.
  Blur is off because it is too heavy for this GPU.
  Apps that need desktop OpenGL 3.1+ (such as kitty) don't start, so they are hidden from the drawer.
- Hyprland needs `ETNA_MESA_DEBUG=linear_pe` to show anything on this display. `comet-session-start` sets it.
- The kernel numbers the display controllers (`/dev/dri/cardN`) differently from boot to boot.
  `comet-session-start` therefore selects the DSI controller by its fixed path, `/dev/dri/by-path/platform-32e80000.display-controller-card`.
  If Hyprland opens the HDMI controller instead, it has no monitor and crashes on the first touch.

## Testing gestures without touching the screen

```sh
sudo python3 tools/fakeswipe.py 540 1235 540 700 300   # bottom-edge swipe up
```

Coordinates are in physical screen pixels (1080×1240).

## Troubleshooting

- The session log is `/tmp/hyprland-session.log`. Crash reports are in `~/.cache/hyprland/`.
- A black screen or a fall back to Mechanix usually means Hyprland didn't start. Check that the display path in `comet-session-start` exists: `ls -l /dev/dri/by-path/`.
- To recover over SSH, run `comet-session mechanix`.
