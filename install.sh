#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

NAME=90-steam-frame-low-latency
LIB=/usr/local/lib/nm-steam-frame-low-latency
DISPATCHER=/etc/NetworkManager/dispatcher.d

if [[ "${1:-}" == --uninstall ]]; then
    rm -rf "$LIB" "$DISPATCHER/$NAME" "$DISPATCHER/pre-down.d/$NAME"
    echo "Uninstalled"
    exit
fi

[[ -f vendor/holo/holo-realtek-firmware-toggles/holo-realtek-firmware-toggles ]] ||
    sudo -u "${SUDO_USER:-root}" git submodule update --init

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp -R vendor/holo/holo-realtek-firmware-toggles "$tmp/"
for p in patches/*.patch; do
    echo "Applying $p"
    patch -s -d "$tmp" -p1 < "$p"
done

install -Dm755 "$tmp/holo-realtek-firmware-toggles/holo-realtek-firmware-toggles" "$LIB/holo-realtek-firmware-toggles"
echo "Installed $LIB/holo-realtek-firmware-toggles"
install -Dm755 "$NAME" "$DISPATCHER/$NAME"
ln -sf "../$NAME" "$DISPATCHER/pre-down.d/$NAME"
echo "Installed $DISPATCHER/$NAME (+ pre-down.d link)"
echo "Done, active on next Steam Frame connect"
