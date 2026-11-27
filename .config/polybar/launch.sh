#!/usr/bin/env bash
# Unified Polybar + auto-hide daemon launcher

BAR="${1:-desktop}"
CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/polybar"
PID_FILE="/tmp/polybar-autohide.pid"

if [ -r "$PID_FILE" ]; then
    old_pid="$(cat "$PID_FILE")"
    if [ -n "$old_pid" ] && kill -0 "$old_pid" 2>/dev/null; then
        kill "$old_pid" 2>/dev/null || true
        sleep 0.2
    fi
    rm -f "$PID_FILE"
fi

if pgrep -x polybar >/dev/null; then
    pkill -x polybar 2>/dev/null || true
    for _ in 1 2 3 4 5 6 7 8 9 10; do
        pgrep -x polybar >/dev/null || break
        sleep 0.2
    done
fi

# Double-fork polybar so it is reparented cleanly and never becomes a child zombie
(polybar "$BAR" -c "${CONF_DIR}/config.ini" >/dev/null 2>&1 &)

exec python3 "${CONF_DIR}/scripts/autohide.py" "$BAR"
