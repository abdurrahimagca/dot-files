#!/bin/sh
set -eu
. /etc/os-release
[ "$ID" = debian ] || { echo 'This bootstrap targets Debian.' >&2; exit 1; }
[ "${VERSION_ID:-0}" -ge 13 ] || { echo 'Debian 13 or newer is required.' >&2; exit 1; }
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
sudo apt-get update
xargs sudo apt-get install -y < "$root/debian/packages.txt"
python3 "$root/install.py"
printf '%s\n' 'Base setup installed. See debian/README.md for additional tools.'
