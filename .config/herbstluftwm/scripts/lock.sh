#!/usr/bin/env bash
# Catppuccin Mocha Base lock screen wrapper for xss-lock and manual lock

if pgrep -x i3lock >/dev/null 2>&1; then
    exit 0
fi

exec i3lock --nofork --color=1e1e2e --ignore-empty-password --show-failed-attempts
