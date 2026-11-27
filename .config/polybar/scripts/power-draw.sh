#!/usr/bin/env bash
# Lightweight power draw readout (shown only while discharging)

BAT="/sys/class/power_supply/BAT0"
[ -r "$BAT/status" ] || exit 0
read -r status < "$BAT/status"

if [ "$status" != "Discharging" ] || [ ! -r "$BAT/power_now" ]; then
    echo ""
    exit 0
fi

read -r microwatts < "$BAT/power_now"
if [ "${microwatts:-0}" -le 0 ]; then
    echo ""
    exit 0
fi

watts=$(awk -v uw="$microwatts" 'BEGIN { printf "%.1f", uw / 1000000 }')
printf '%%{T2}%%{F#fab387}󱐋%%{F-}%%{T-} %sW\n' "$watts"
