#!/usr/bin/env bash
# Desktop external monitor profile (1920x1080 @ 75Hz)

xrandr \
    --dpi 96 \
    --output eDP-1 --off \
    --output HDMI-1 --mode 1920x1080 --rate 75 --pos 0x0 --primary \
    --output DP-1 --off \
    --output DP-2 --off

echo "Xft.dpi: 96" | xrdb -merge
hc detect_monitors
hc pad 0 0 0 0 0

export HLWM_GAP=8
export HLWM_BORDER=2
export HLWM_TITLE_PX=13
export POLYBAR_BAR="desktop"
