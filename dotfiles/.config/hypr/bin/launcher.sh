#!/bin/sh
# Toggle the app drawer
pkill -x wofi && exit 0
exec wofi --show drun --conf "$HOME/.config/wofi/config" --style "$HOME/.config/wofi/style.css"
