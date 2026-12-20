#!/bin/sh
# On-screen keyboard (wvkbd): start hidden | toggle | show | hide
KBD="$HOME/.local/bin/wvkbd-mobintl"
NAME=wvkbd-mobintl
running() { pgrep -u "$(id -u)" -x "$NAME" >/dev/null; }
case "$1" in
  start)
    [ -x "$KBD" ] || exit 0
    # A keyboard from a previous session may still be shutting down.
    for _ in 1 2 3 4 5 6; do running || break; sleep 0.5; done
    running && exit 0
    exec "$KBD" --hidden -L 300 -H 300 -R 12 \
      --bg 0b0d12e6 --fg 1c1f2a --fg-sp 5a1018 \
      --press c8102e --press-sp f2b705 \
      --text f2e6c9 --text-sp f2b705 \
      --fn "JetBrains Mono Bold 17" ;;
  toggle) pkill -RTMIN -x "$NAME" || { "$0" start & sleep 0.5; pkill -USR2 -x "$NAME"; } ;;
  show)   pkill -USR2 -x "$NAME" ;;
  hide)   pkill -USR1 -x "$NAME" ;;
esac
