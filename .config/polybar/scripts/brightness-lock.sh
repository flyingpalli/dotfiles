#!/bin/bash

LOCK_FILE="/tmp/polybar-brightness-lock"
DEVICE="intel_backlight"
BRIGHTNESS_FILE="/sys/class/backlight/$DEVICE/actual_brightness"
MAX_BRIGHTNESS_FILE="/sys/class/backlight/$DEVICE/max_brightness"

if [ "$1" == "toggle" ]; then
    if [ -f "$LOCK_FILE" ]; then
        rm -f "$LOCK_FILE"
    else
        touch "$LOCK_FILE"
    fi
    exit 0
fi

if [ "$1" == "up" ]; then
    if [ ! -f "$LOCK_FILE" ]; then
        sudo brightnessctl -d "$DEVICE" s +10%
    fi
    exit 0
fi

if [ "$1" == "down" ]; then
    if [ ! -f "$LOCK_FILE" ]; then
        sudo brightnessctl -d "$DEVICE" s 10%-
    fi
    exit 0
fi

if [ "$1" == "print" ]; then
    locked=0
    if [ -f "$LOCK_FILE" ]; then
        locked=1
    fi
    
    if [ -f "$BRIGHTNESS_FILE" ]; then
        current=$(cat "$BRIGHTNESS_FILE")
        max=$(cat "$MAX_BRIGHTNESS_FILE")
    else
        current=50
        max=100
        if command -v brightnessctl >/dev/null; then
            output=$(sudo brightnessctl -d $DEVICE -m 2>/dev/null)
            if [ -n "$output" ]; then
                pct=$(echo "$output" | awk -F, '{print substr($4, 0, length($4)-1)}')
                current=$pct
                max=100
            fi
        fi
    fi
    
    pct=$(( 100 * current / max ))
    width=5
    pos=$(( (pct * width) / 100 ))
    if [ $pos -ge $width ]; then
        pos=$((width - 1))
    fi
    
    color_fill="%{F#f9e2af}"
    color_indicator="%{F#ffffff}"
    color_empty="%{F#cdd6f4}"
    reset="%{F-}"
    
    indicator="|"
    if [ $locked -eq 1 ]; then
        indicator="X"
    fi
    
    bar_str=""
    for (( i=0; i<width; i++ )); do
        if [ $i -lt $pos ]; then
            bar_str="${bar_str}${color_fill}=${reset}"
        elif [ $i -eq $pos ]; then
            bar_str="${bar_str}${color_indicator}${indicator}${reset}"
        else
            bar_str="${bar_str}${color_empty}=${reset}"
        fi
    done
    
    echo "${bar_str}"
fi
