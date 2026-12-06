#!/bin/sh
# Starts the Nix daemon and waits for its socket, then runs the container command.
socket=/nix/var/nix/daemon-socket/socket
if [ "$(id -u)" = 0 ] && ! pidof nix-daemon >/dev/null 2>&1; then
    # The socket of a previous container may remain on the Nix volume.
    rm -f "$socket"
    /nix/var/nix/profiles/default/bin/nix-daemon >/tmp/nix-daemon.log 2>&1 &
    i=0
    while [ ! -S "$socket" ] && [ "$i" -lt 100 ]; do
        sleep 0.1
        i=$((i + 1))
    done
fi
exec "$@"
