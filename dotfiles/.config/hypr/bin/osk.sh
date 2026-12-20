#!/bin/sh
# On-screen keyboard (wvkbd): start hidden | toggle | show | hide
KBD="$HOME/.local/bin/wvkbd-mobintl"
case "$1" in
  start)
    [ -x "$KBD" ] || exit 0
    pgrep -f wvkbd-mobintl >/dev/null && exit 0
    exec "$KBD" --hidden -L 300 -H 300 -R 12 \
      --bg 0b0d12e6 --fg 1c1f2a --fg-sp 5a1018 \
      --press c8102e --press-sp f2b705 \
      --text f2e6c9 --text-sp f2b705 \
      --fn "JetBrains Mono Bold 17" ;;
  toggle) pkill -RTMIN -f wvkbd-mobintl || { "$0" start & sleep 0.5; pkill -USR2 -f wvkbd-mobintl; } ;;
  show)   pkill -USR2 -f wvkbd-mobintl ;;
  hide)   pkill -USR1 -f wvkbd-mobintl ;;
esac
