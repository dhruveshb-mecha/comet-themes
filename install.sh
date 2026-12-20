#!/bin/sh
# Install the Comet Hyprland theme on a Mecha Comet (Fedora, aarch64).
#
#   ./install.sh                 full install
#   ./install.sh --no-packages   skip dnf (packages already installed)
#   ./install.sh --no-build      skip building hyprgrass and wvkbd
#   ./install.sh --no-greetd     do not touch the login manager (start Hyprland yourself)
#
# Safe to run again: configs are overwritten, existing ones are backed up once
# to <file>.pre-comet.
set -eu

REPO=$(cd "$(dirname "$0")" && pwd)
SRC="${XDG_CACHE_HOME:-$HOME/.cache}/comet-themes/src"

HYPRGRASS_URL=https://github.com/horriblename/hyprgrass
HYPRGRASS_REV=50e166017adc294c0c780c123022deebe99a4b05   # v0.8.2, pinned for Hyprland 0.57.x
WVKBD_URL=https://github.com/jjsullivan5196/wvkbd
WVKBD_REV=a7a1d7fd0af0a0bb0bb5e193eb849078ad9095a6

PACKAGES="hyprland waybar wofi foot swaybg fastfetch
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
  jetbrains-mono-fonts-all fontawesome-fonts-all
  python3-pillow python3-evdev"
BUILD_PACKAGES="hyprland-devel gcc gcc-c++ meson ninja-build cmake glm-devel git-core
  wayland-devel pango-devel cairo-devel libxkbcommon-devel scdoc"

do_packages=1 do_build=1 do_greetd=1
for arg in "$@"; do
  case "$arg" in
    --no-packages) do_packages=0 ;;
    --no-build)    do_build=0 ;;
    --no-greetd)   do_greetd=0 ;;
    -h|--help)     sed -n 2,10p "$0"; exit 0 ;;
    *) echo "unknown option: $arg" >&2; exit 1 ;;
  esac
done

step() { printf '\n\033[1;31m==>\033[0m \033[1m%s\033[0m\n' "$*"; }

backup() {  # keep the first version of a file we are about to replace
  [ -e "$1" ] && [ ! -e "$1.pre-comet" ] && cp -a "$1" "$1.pre-comet" || true
}

install_file() {  # install_file <src> <dest> [mode]
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && ! cmp -s "$1" "$2"; then backup "$2"; fi
  install -m "${3:-644}" "$1" "$2"
}

# ---------------------------------------------------------------- packages
if [ $do_packages = 1 ]; then
  step "Installing packages"
  sudo dnf -y copr enable sdegler/hyprland
  # shellcheck disable=SC2086
  sudo dnf -y install $PACKAGES $BUILD_PACKAGES
fi

# ---------------------------------------------------------------- builds
fetch() {  # fetch <url> <rev> <dir>
  if [ ! -d "$3/.git" ]; then git clone -q "$1" "$3"; fi
  git -C "$3" fetch -q origin
  git -C "$3" checkout -q "$2"
}

if [ $do_build = 1 ]; then
  mkdir -p "$SRC"

  step "Building hyprgrass (touch gestures plugin)"
  fetch "$HYPRGRASS_URL" "$HYPRGRASS_REV" "$SRC/hyprgrass"
  ( cd "$SRC/hyprgrass"
    [ -d build ] || meson setup build --buildtype=release
    ninja -C build )
  install -Dm755 "$SRC/hyprgrass/build/src/libhyprgrass.so" "$HOME/.local/lib/hyprgrass/libhyprgrass.so"

  step "Building wvkbd (on-screen keyboard)"
  fetch "$WVKBD_URL" "$WVKBD_REV" "$SRC/wvkbd"
  make -C "$SRC/wvkbd" -s
  install -Dm755 "$SRC/wvkbd/wvkbd-mobintl" "$HOME/.local/bin/wvkbd-mobintl"
fi

# ---------------------------------------------------------------- configs
step "Installing configs"
( cd "$REPO/dotfiles" && find . -type f ) | while read -r f; do
  f=${f#./}
  mode=644; [ -x "$REPO/dotfiles/$f" ] && mode=755
  install_file "$REPO/dotfiles/$f" "$HOME/$f" $mode
done

# hyprland.lua: start from the stock config shipped with Hyprland, then load the theme.
HYPR="$HOME/.config/hypr/hyprland.lua"
if [ ! -e "$HYPR" ] && [ -e /usr/share/hypr/hyprland.lua ]; then
  cp /usr/share/hypr/hyprland.lua "$HYPR"
fi
touch "$HYPR"
if ! grep -q 'require("comet")' "$HYPR"; then
  printf '\n-- Comet theme + touch gestures\nrequire("comet")\n' >> "$HYPR"
fi

step "Installing wallpaper"
WALL="$HOME/.config/hypr/arc-wallpaper.png"
if ! python3 "$REPO/tools/make_wallpaper.py" "$WALL" 2>/dev/null; then
  install_file "$REPO/assets/arc-wallpaper.png" "$WALL"
fi

# Put the Arc Terminal first in the launcher.
rm -f "${XDG_CACHE_HOME:-$HOME/.cache}/wofi-drun"

systemctl --user daemon-reload 2>/dev/null || true

# ---------------------------------------------------------------- session
step "Installing session scripts"
install_file "$REPO/session/comet-session-start" "$HOME/.local/bin/comet-session-start" 755
install_file "$REPO/session/comet-session"       "$HOME/.local/bin/comet-session" 755
[ -e "$HOME/.config/comet-session-default" ] || echo hyprland > "$HOME/.config/comet-session-default"

if [ $do_greetd = 1 ]; then
  step "Making Hyprland the boot session (greetd)"
  CONF=/etc/greetd/config.toml
  START="$HOME/.local/bin/comet-session-start"
  [ -e "$CONF.pre-comet" ] || sudo cp -a "$CONF" "$CONF.pre-comet"
  if grep -q '^\[initial_session\]' "$CONF"; then
    sudo sed -i "/^\[initial_session\]/,/^\[/ s|^command *=.*|command = \"$START\"|" "$CONF"
  else
    printf '\n[initial_session]\ncommand = "%s"\nuser = "%s"\n' "$START" "$(id -un)" | sudo tee -a "$CONF" >/dev/null
  fi
fi

step "Done"
cat <<MSG
Start Hyprland now : comet-session hyprland
Back to Mechanix   : comet-session mechanix
Boot default       : comet-session default hyprland|mechanix
MSG
