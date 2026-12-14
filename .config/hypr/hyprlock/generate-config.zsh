#!/usr/bin/env zsh

LOCKSCREEN_MONITORS=(DP-2 eDP-1)
HYPRLOCK_ROOT="${0:a:h}"
OUTPUT_FILENAME="${HYPRLOCK_ROOT:h}/hyprlock.conf"

cat "$HYPRLOCK_ROOT/head.conf" > "$OUTPUT_FILENAME"

for MONITOR in "${LOCKSCREEN_MONITORS[@]}"; do
  sed "s/\$main_monitor/$MONITOR/g" "$HYPRLOCK_ROOT/dynamic.conf" >> "$OUTPUT_FILENAME"
done

