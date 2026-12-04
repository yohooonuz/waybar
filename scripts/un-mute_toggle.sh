#!/usr/bin/env bash

CACHE_FILE="/tmp/prev_volume"

CURRENT_VOLUME=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print $2}')
CURRENT_VOLUME=$(python3 -c "import sys; print(round(float(sys.argv[1]) * 100))" "$CURRENT_VOLUME")

if [[ -f "$CACHE_FILE" ]]; then
    OLD_VOLUME=$(cat "$CACHE_FILE")

    wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ "$OLD_VOLUME"%

    rm "$CACHE_FILE"
else
    echo "$CURRENT_VOLUME" >"$CACHE_FILE"

    wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 0%
fi
