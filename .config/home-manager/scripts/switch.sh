#!/bin/sh
set -eu
config_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
. "$config_dir/scripts/profile.sh"
"$config_dir/scripts/build.sh"
if [ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi
export PATH="${APO_NIX_PROFILE:-$HOME/.nix-profile}/bin:/nix/var/nix/profiles/default/bin:$PATH"
export NIX_CONFIG="${NIX_CONFIG:-}
experimental-features = nix-command flakes"
# Home Manager preserves pre-existing files/directories instead of deleting them.
exec "$HOME/.local/state/nix-migration/result/home-path/bin/home-manager" \
  -b "pre-nix-$(date +%Y%m%d-%H%M%S)" switch \
  --flake "path:$config_dir#$APO_PROFILE"
