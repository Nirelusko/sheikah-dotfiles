#!/usr/bin/env bash
# Pick a wallpaper with rofi and apply it to every connected monitor with mpvpaper.
set -euo pipefail

wallpaper_dir="$HOME/Pictures/Wallpapers"
state_dir="$HOME/.local/state/hypr"
state_file="$state_dir/last-wallpaper"

[ -d "$wallpaper_dir" ] || exit 0
mkdir -p "$state_dir"

chosen=$(find "$wallpaper_dir" -maxdepth 1 -type f \
  \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \) \
  -printf '%f\n' | sort | rofi -dmenu -p 'Wallpaper')
[ -n "$chosen" ] || exit 0

image="$wallpaper_dir/$chosen"
printf '%s\n' "$image" > "$state_file"

pkill -f '^mpvpaper' 2>/dev/null || true
sleep 0.2
for monitor in $(hyprctl monitors -j | jq -r '.[].name'); do
  mpvpaper -o "no-audio loop" "$monitor" "$image" >/dev/null 2>&1 &
done
