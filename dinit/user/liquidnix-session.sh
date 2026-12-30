#!/bin/sh
set -u

services='liquidnix-panels liquidnix-dock liquidnix-wallpaper liquidnix-wallpaper-setup liquidnix-idle liquidnix-finder liquidnix-clipboard-text liquidnix-clipboard-image liquidnix-clipboard-keep liquidnix-password liquidnix-night liquidnix-look liquidnix-first liquidnix-update'

export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-}"
export DISPLAY="${DISPLAY:-}"
export HYPRLAND_INSTANCE_SIGNATURE="${HYPRLAND_INSTANCE_SIGNATURE:-}"
export XDG_CURRENT_DESKTOP="${XDG_CURRENT_DESKTOP:-}"
export XDG_SESSION_TYPE="${XDG_SESSION_TYPE:-}"
export DCONF_PROFILE="${DCONF_PROFILE:-}"
export QT_QPA_PLATFORMTHEME="${QT_QPA_PLATFORMTHEME:-}"
PATH="/usr/local/bin:/usr/bin:/bin${PATH:+:$PATH}"
export PATH

if ! dinitctl --user list >/dev/null 2>&1; then
    dinit --user --quiet liquidnix-session-manager >/dev/null 2>&1 &
    count=0
    while ! dinitctl --user list >/dev/null 2>&1; do
        count=$((count + 1))
        if [ "$count" -ge 50 ]; then
            echo 'liquidnix-session: user dinit did not start' >&2
            exit 1
        fi
        sleep 0.1
    done
fi

dinitctl --user setenv \
    "WAYLAND_DISPLAY=$WAYLAND_DISPLAY" \
    "DISPLAY=$DISPLAY" \
    "HYPRLAND_INSTANCE_SIGNATURE=$HYPRLAND_INSTANCE_SIGNATURE" \
    "XDG_CURRENT_DESKTOP=$XDG_CURRENT_DESKTOP" \
    "XDG_SESSION_TYPE=$XDG_SESSION_TYPE" \
    "PATH=${PATH:-}" \
    "DCONF_PROFILE=$DCONF_PROFILE" \
    "QT_QPA_PLATFORMTHEME=$QT_QPA_PLATFORMTHEME" || exit 1

for service in $services; do
    if dinitctl --user is-started "$service" >/dev/null 2>&1; then
        dinitctl --user --quiet restart "$service" || true
    else
        dinitctl --user --quiet start "$service" || true
    fi
done

dinitctl --user --quiet start liquidnix-session || true
