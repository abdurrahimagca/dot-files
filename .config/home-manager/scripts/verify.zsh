#!/bin/zsh
set -eu
failed=0
for tool in zsh git gh rg fd bat jq fzf zoxide nvim hx tmux zellij lazygit yazi go node npm pnpm python3 uv act hunk mosh glow herdr; do
  resolved=$(whence -p "$tool") || resolved="missing"
  case "$resolved" in
    "${APO_NIX_PROFILE:-$HOME/.nix-profile}/bin/"*|/nix/store/*)
      printf '%-10s %s\n' "$tool" "$resolved" ;;
    *)
      printf 'FAIL %-10s %s\n' "$tool" "$resolved"
      failed=1 ;;
  esac
done
node --version
python3 --version
go version
nvm --version
git config --get credential.https://github.com.helper
exit "$failed"
