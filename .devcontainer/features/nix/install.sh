#!/bin/sh
set -eu

# Install multi-user Nix, so non-root users reach the store through the daemon whatever their UID.
# Skip the nixpkgs channel, as flakes bring their own nixpkgs.
apt-get update
apt-get install -y --no-install-recommends curl xz-utils
curl -sSfL "https://releases.nixos.org/nix/nix-${VERSION}/install" | sh -s -- --daemon --no-channel-add --yes
apt-get purge -y --auto-remove curl xz-utils
rm -rf /var/lib/apt/lists/*

# Containers lack the namespaces for sandboxed builds.
cat >>/etc/nix/nix.conf <<CONF
sandbox = false
experimental-features = nix-command flakes
warn-dirty = false
CONF

install -m 755 entrypoint.sh /usr/local/share/nix-entrypoint.sh
