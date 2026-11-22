#!/bin/sh
# Paints i3's focused-window border in the GTK theme's accent colour.
#
# Reads the selection colour the active GTK 3 theme defines
# (theme_selected_bg_color), publishes it as the X resource i3wm.accent,
# which the i3 config reads with set_from_resource, and reloads i3 when it
# changed. Then it keeps watching the theme setting, so picking another
# accent in Settings > Appearance repaints the border at once.
set -u

# Prints the CSS of GTK 3 theme $1, or fails when no theme dir has it.
theme_css() {
  for dir in "$HOME/.local/share/themes" "$HOME/.themes" /usr/share/themes; do
    res="$dir/$1/gtk-3.0/gtk.gresource"
    if [ -f "$res" ]; then
      # Compiled themes (Yaru) keep their CSS inside a GResource bundle.
      gresource extract "$res" \
        "$(gresource list "$res" | grep '/gtk\.css$' | head -n 1)"
      return
    elif [ -f "$dir/$1/gtk-3.0/gtk.css" ]; then
      cat "$dir/$1/gtk-3.0/gtk.css"
      return
    fi
  done
  return 1
}

# Prints the active theme's accent as #rrggbb, or nothing without one.
theme_accent() {
  theme=$(gsettings get org.gnome.desktop.interface gtk-theme | tr -d "'")
  hex='#[0-9A-Fa-f]\{6\}'
  theme_css "$theme" |
    sed -n "s/^@define-color theme_selected_bg_color \($hex\);.*/\1/p" |
    head -n 1
}

# Publishes the accent and reloads i3 only when the value changed, so a
# reload never triggers another one.
apply() {
  accent=$(theme_accent)
  [ -n "$accent" ] || return 0
  current=$(xrdb -query | sed -n 's/^i3wm\.accent:[[:space:]]*//p')
  [ "$current" = "$accent" ] && return 0
  echo "i3wm.accent: $accent" | xrdb -merge
  i3-msg reload >/dev/null
}

apply
gsettings monitor org.gnome.desktop.interface gtk-theme |
  while read -r _; do apply; done
