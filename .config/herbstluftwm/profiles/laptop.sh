#!/usr/bin/env bash
# Laptop display profile (2560x1600 HiDPI)

xrandr \
    --dpi 169 \
    --output eDP-1 --mode 2560x1600 --rate 60 --pos 0x0 --primary \
    --output HDMI-1 --off \
    --output DP-1 --off \
    --output DP-2 --off

echo "Xft.dpi: 169" | xrdb -merge
hc detect_monitors
hc pad 0 0 0 0 0

export HLWM_GAP=10
export HLWM_BORDER=3
export HLWM_TITLE_PX=18
export POLYBAR_BAR="laptop"
