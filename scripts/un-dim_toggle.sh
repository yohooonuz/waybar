#!/usr/bin/env bash

CACHE_FILE="/tmp/prev_brightness"
CACHE_FILE_EX="/tmp/prev_brightness_ex"

CURRENT_BRIGHTNESS=$(cat /sys/class/backlight/intel_backlight/brightness)
CURRENT_BRIGHTNESS_EX=$(ddcutil --bus=4 getvcp 10 -t | awk -F " " '{print $4}')

if [[ -f "$CACHE_FILE" ]]; then
    OLD_BRIGHTNESS=$(cat "$CACHE_FILE")
    OLD_BRIGHTNESS_EX=$(cat "$CACHE_FILE_EX")

    brightnessctl -n s "$OLD_BRIGHTNESS"

    ddcutil --bus=4 setvcp 10 "$OLD_BRIGHTNESS_EX"
    pkill -SIGRTMIN+8 waybar

    rm "$CACHE_FILE"
    rm "$CACHE_FILE_EX"
else
    echo "$CURRENT_BRIGHTNESS_EX" >"$CACHE_FILE_EX"
    echo "$CURRENT_BRIGHTNESS" >"$CACHE_FILE"

    brightnessctl -n s 0

    ddcutil --bus=4 setvcp 10 0
    pkill -SIGRTMIN+8 waybar
fi
