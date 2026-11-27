#!/usr/bin/env bash
# Zero-poll brightness and lock indicator for Polybar (custom/ipc driven)

LOCK_FILE="/tmp/polybar-brightness-lock"
DEVICE="intel_backlight"
BRIGHTNESS_FILE="/sys/class/backlight/${DEVICE}/actual_brightness"
MAX_BRIGHTNESS_FILE="/sys/class/backlight/${DEVICE}/max_brightness"

refresh_bar() {
    polybar-msg action "#brightness.hook.0" >/dev/null 2>&1 || true
}

print_status() {
    local current max pct icon color

    if [ -r "$BRIGHTNESS_FILE" ] && [ -r "$MAX_BRIGHTNESS_FILE" ]; then
        read -r current < "$BRIGHTNESS_FILE"
        read -r max < "$MAX_BRIGHTNESS_FILE"
        pct=$(( (100 * current + max / 2) / max ))
    else
        pct=0
    fi

    if [ -f "$LOCK_FILE" ]; then
        icon="󰌾"
        color="#fab387"
    elif [ "$pct" -ge 70 ]; then
        icon="󰃠"
        color="#f9e2af"
    elif [ "$pct" -ge 35 ]; then
        icon="󰃟"
        color="#f9e2af"
    else
        icon="󰃞"
        color="#f9e2af"
    fi

    printf '%%{T2}%%{F%s}%s%%{F-}%%{T-} %d%%\n' "$color" "$icon" "$pct"
}

case "${1:-print}" in
    toggle)
        if [ -f "$LOCK_FILE" ]; then
            rm -f "$LOCK_FILE"
        else
            touch "$LOCK_FILE"
        fi
        refresh_bar
        ;;
    up)
        if [ ! -f "$LOCK_FILE" ]; then
            brightnessctl -d "$DEVICE" s +10% >/dev/null 2>&1
            refresh_bar
        fi
        ;;
    down)
        if [ ! -f "$LOCK_FILE" ]; then
            brightnessctl -d "$DEVICE" s 10%- >/dev/null 2>&1
            refresh_bar
        fi
        ;;
    print)
        print_status
        ;;
esac
