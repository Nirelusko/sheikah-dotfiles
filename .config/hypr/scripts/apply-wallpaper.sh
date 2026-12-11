#!/usr/bin/env bash
# Restore the last wallpaper chosen with wallpaper.sh at Hyprland startup.
set -euo pipefail

state_file="$HOME/.local/state/hypr/last-wallpaper"
[ -f "$state_file" ] || exit 0
image=$(cat "$state_file")
[ -f "$image" ] || exit 0

for monitor in $(hyprctl monitors -j | jq -r '.[].name'); do
  mpvpaper -o "no-audio loop" "$monitor" "$image" >/dev/null 2>&1 &
done
