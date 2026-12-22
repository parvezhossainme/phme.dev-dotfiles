#!/usr/bin/env bash

# Start ML4W Welcome App
if [ ! -f $HOME/.cache/ml4w-welcome-autostart ]; then
    echo ":: Starting ML4W Welcome App ..."
    sleep 2
    qs ipc call welcome toggle
else
    echo ":: Autostart of ML4W Welcome App disabled."
fi
