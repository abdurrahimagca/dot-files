# Sourced by build.sh and switch.sh. Override with APO_PROFILE=your-profile.
if [ -z "${APO_PROFILE:-}" ]; then
  case "$(uname -s):$(uname -m)" in
    Darwin:arm64) APO_PROFILE=apo-mac ;;
    Linux:x86_64) APO_PROFILE=apo-linux ;;
    Linux:aarch64) APO_PROFILE=apo-linux-arm ;;
    *) echo 'Add a profile in profiles.nix and select it with APO_PROFILE.' >&2; exit 1 ;;
  esac
fi
export APO_PROFILE
