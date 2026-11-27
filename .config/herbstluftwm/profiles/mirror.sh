#!/usr/bin/env bash
# Mirror display profile (eDP-1 + DP-1 at 1920x1080)

xrandr \
    --dpi 156 \
    --output eDP-1 --mode 1920x1080 --rate 60 --pos 0x0 --primary \
    --output DP-1 --mode 1920x1080 --rate 60 --pos 0x0 \
    --output HDMI-1 --off \
    --output DP-2 --off

echo "Xft.dpi: 156" | xrdb -merge
hc set_monitors 1920x1080+0+0
hc pad 0 0 0 0 0

export HLWM_GAP=8
export HLWM_BORDER=2
export HLWM_TITLE_PX=13
export POLYBAR_BAR="mirror"
