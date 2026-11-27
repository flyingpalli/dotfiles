#!/usr/bin/env bash
# Catppuccin Mocha Mauve OSD helper for volume and brightness keys

set -euo pipefail

LOCK_FILE="/tmp/polybar-brightness-lock"
DEVICE="intel_backlight"

notify_bar() {
    local id="$1"
    local icon="$2"
    local title="$3"
    local value="$4"
    local urgency="${5:-low}"
    dunstify -a "osd" -u "$urgency" -r "$id" \
        -h "int:value:${value}" \
        -h "string:x-dunst-stack-tag:${title}" \
        "${icon}  ${title}" "${value}%"
}

case "${1:-}" in
    vol-up)
        wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
        wpctl set-volume -l 1.2 @DEFAULT_AUDIO_SINK@ 5%+
        vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf "%d", $2 * 100}')
        notify_bar 9910 "󰕾" "Volume" "$vol"
        ;;
    vol-down)
        wpctl set-mute @DEFAULT_AUDIO_SINK@ 0
        wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
        vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf "%d", $2 * 100}')
        notify_bar 9910 "󰖀" "Volume" "$vol"
        ;;
    vol-mute)
        wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
        if wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q MUTED; then
            notify_bar 9910 "󰝟" "Volume Muted" 0
        else
            vol=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{printf "%d", $2 * 100}')
            notify_bar 9910 "󰕾" "Volume" "$vol"
        fi
        ;;
    mic-mute)
        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
        if wpctl get-volume @DEFAULT_AUDIO_SOURCE@ | grep -q MUTED; then
            dunstify -a "osd" -u low -r 9911 "󰍭  Microphone" "Muted"
        else
            dunstify -a "osd" -u low -r 9911 "󰍬  Microphone" "Active"
        fi
        ;;
    bright-up)
        if [ -f "$LOCK_FILE" ]; then
            dunstify -a "osd" -u low -r 9912 "󰌾  Brightness Locked" "Click bar icon to unlock"
            exit 0
        fi
        brightnessctl -d "$DEVICE" s +10% >/dev/null
        polybar-msg action "#brightness.hook.0" >/dev/null 2>&1 || true
        pct=$(brightnessctl -d "$DEVICE" -m | awk -F, '{gsub(/%/,"",$4); print $4}')
        notify_bar 9912 "󰃠" "Brightness" "$pct"
        ;;
    bright-down)
        if [ -f "$LOCK_FILE" ]; then
            dunstify -a "osd" -u low -r 9912 "󰌾  Brightness Locked" "Click bar icon to unlock"
            exit 0
        fi
        brightnessctl -d "$DEVICE" s 10%- >/dev/null
        polybar-msg action "#brightness.hook.0" >/dev/null 2>&1 || true
        pct=$(brightnessctl -d "$DEVICE" -m | awk -F, '{gsub(/%/,"",$4); print $4}')
        notify_bar 9912 "󰃞" "Brightness" "$pct"
        ;;
esac
