#!/usr/bin/env bash
monitor="$(cat "$HOME/.config/ml4w/settings/system-monitor" 2>/dev/null)"
[ -n "$monitor" ] || monitor="btop"
$(cat "$HOME/.config/ml4w/settings/terminal.sh") --class dotfiles-floating -e "$monitor"
