#!/bin/sh
# Make the stock Mechanix session start on boot again. Configs in ~/.config are
# left in place (originals, if any, sit next to them as <file>.pre-comet).
set -eu
CONF=/etc/greetd/config.toml
sudo sed -i '/^\[initial_session\]/,/^\[/ s|^command *=.*|command = "/usr/bin/mechanix-session"|' "$CONF"
rm -f "$HOME/.config/comet-session" "$HOME/.config/comet-session-default"
rm -f "$HOME/.local/bin/comet-session-start" "$HOME/.local/bin/comet-session"
echo "Mechanix will start on next boot. To switch now:"
echo "  sudo sh -c 'rm -f /run/greetd.run; systemctl restart greetd'"
