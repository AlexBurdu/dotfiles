# shellcheck shell=bash
platform linux
module "i3 — tiling window manager (AeroSpace's bindings on Linux)"

link config ~/.config/i3/config \
  "Workspace layout, window rules, and keybindings"
link i3status.conf ~/.config/i3status/config \
  "Status blocks and colours on the right of i3bar"
link theme_accent.sh ~/.config/i3/theme_accent.sh \
  "Paints the focus border in the GTK theme's accent colour"
