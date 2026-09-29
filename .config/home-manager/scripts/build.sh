#!/bin/sh
set -eu
config_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
. "$config_dir/scripts/profile.sh"
build_dir="$HOME/.local/state/nix-migration"
mkdir -p "$build_dir"
if ! command -v nix >/dev/null 2>&1; then
  if [ -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]; then
    . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
  fi
fi
if command -v nix >/dev/null 2>&1; then
  nix_bin=$(command -v nix)
elif [ -x /nix/var/nix/profiles/default/bin/nix ]; then
  nix_bin=/nix/var/nix/profiles/default/bin/nix
else
  echo "Install Nix first, then rerun this script." >&2
  exit 1
fi
exec "$nix_bin" --extra-experimental-features 'nix-command flakes' build \
  "path:$config_dir#homeConfigurations.$APO_PROFILE.activationPackage" \
  --out-link "$build_dir/result" "$@"
