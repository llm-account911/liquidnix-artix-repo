#!/bin/sh
for svc in liquidnix-panels liquidnix-dock liquidnix-wallpaper liquidnix-idle liquidnix-finder liquidnix-clipboard-text liquidnix-clipboard-image liquidnix-clipboard-keep liquidnix-password liquidnix-night liquidnix-look liquidnix-first liquidnix-update; do
    dinit -q "$svc" start 2>/dev/null || true
done
exit 0
