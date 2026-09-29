# Nix installer manages the system daemon initialization. This also covers
# non-login shells and applications that start with a minimal environment.
if [[ -z ${NIX_PROFILES:-} && -r /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi
[[ -r "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
typeset -U path
path=("${APO_NIX_PROFILE:-$HOME/.nix-profile}/bin" /nix/var/nix/profiles/default/bin
  "$HOME/.local/bin" "$HOME/.cargo/bin" "$HOME/go/bin" $path)
export PATH
