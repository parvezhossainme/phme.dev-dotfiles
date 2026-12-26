#!/usr/bin/env bash
# Toggle Hyprland animations at runtime (works with the Lua config).

if ! command -v hyprctl >/dev/null 2>&1; then
    echo "hyprctl not found" >&2
    exit 1
fi

state=$(hyprctl getoption animations:enabled -j 2>/dev/null | jq -r '.bool // empty')

if [ "$state" = "true" ]; then
    hyprctl eval 'hl.config({animations={enabled=false}})' >/dev/null
    echo ":: Animations disabled"
else
    hyprctl eval 'hl.config({animations={enabled=true}})' >/dev/null
    echo ":: Animations enabled"
fi
