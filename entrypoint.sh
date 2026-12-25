#!/bin/bash
set -euo pipefail

export HOME=/home/user
export XDG_RUNTIME_DIR=/tmp/xdg
export WAYLAND_DISPLAY=wayland-1
export XDG_SESSION_TYPE=wayland
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
export TERMINAL=foot
export WINEPREFIX="$HOME/.wine"
export WLR_BACKENDS=headless,libinput
export WLR_LIBINPUT_NO_DEVICES=1
export WLR_RENDERER=gles2
export WLR_DRM_DEVICES=/dev/dri/renderD128
export GBM_BACKEND=nvidia-drm
export LIBSEAT_BACKEND=noop
export WLR_NO_HARDWARE_CURSORS=1
export __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/10_nvidia.json
export __GLX_VENDOR_LIBRARY_NAME=nvidia

mkdir -p "$XDG_RUNTIME_DIR" "$HOME/.config/sunshine"
chmod 700 "$XDG_RUNTIME_DIR"

export DBUS_SESSION_BUS_ADDRESS="unix:path=$XDG_RUNTIME_DIR/bus"
dbus-daemon --session --address="$DBUS_SESSION_BUS_ADDRESS" --fork --nopidfile
for _ in $(seq 1 50); do
    [ -S "$XDG_RUNTIME_DIR/bus" ] && break
    sleep 0.1
done
if [ ! -S "$XDG_RUNTIME_DIR/bus" ]; then
    echo "dbus session socket did not appear" >&2
    exit 1
fi

pipewire >&2 &
for _ in $(seq 1 50); do
    [ -S "$XDG_RUNTIME_DIR/pipewire-0" ] && break
    sleep 0.1
done
wireplumber >&2 &
pipewire-pulse >&2 &
export PULSE_SERVER="unix:$XDG_RUNTIME_DIR/pulse/native"
for _ in $(seq 1 50); do
    [ -S "$XDG_RUNTIME_DIR/pulse/native" ] && break
    sleep 0.1
done
if [ ! -S "$XDG_RUNTIME_DIR/pulse/native" ]; then
    echo "pipewire-pulse socket did not appear" >&2
    exit 1
fi

if [ -f /etc/sunshine-config/sunshine.conf ]; then
    install -m 0644 /etc/sunshine-config/sunshine.conf "$HOME/.config/sunshine/sunshine.conf"
fi
if [ -f /etc/sunshine-config/apps.json ]; then
    install -m 0644 /etc/sunshine-config/apps.json "$HOME/.config/sunshine/apps.json"
fi

sway --unsupported-gpu -c /etc/sunshine/sway.conf >&2 &
for _ in $(seq 1 50); do
    [ -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ] && break
    sleep 0.1
done
if [ ! -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ]; then
    echo "sway wayland socket did not appear" >&2
    exit 1
fi

export DISPLAY=
for _ in $(seq 1 50); do
    for sock in /tmp/.X11-unix/X*; do
        [ -S "$sock" ] || continue
        export DISPLAY=":${sock##*X}"
        break 2
    done
    sleep 0.1
done
if [ -z "$DISPLAY" ]; then
    echo "warning: Xwayland display socket not found" >&2
fi

if [ ! -f "$WINEPREFIX/system.reg" ]; then
    echo "initializing wine prefix at $WINEPREFIX" >&2
    WINEDEBUG=-all timeout 120 wineboot -u >&2 || true
    wineserver -w >&2 || true
fi
if [ -d "$WINEPREFIX/dosdevices" ]; then
    ln -sfn /data "$WINEPREFIX/dosdevices/d:"
fi

exec sunshine "$HOME/.config/sunshine/sunshine.conf"
