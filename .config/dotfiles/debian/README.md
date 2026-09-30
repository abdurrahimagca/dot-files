# Debian

Run `sh ~/.config/dotfiles/debian/bootstrap.sh` on Debian 13 or newer.
It installs the apt baseline and links the shared configs. This script has
been syntax-checked on macOS, not exercised on a Debian host.

Debian calls fd `fdfind`, bat `batcat`, and the Helix package `hx`;
the shell aliases cover fd and bat. Start `zsh` to try the shell before
changing your login shell with `chsh -s /bin/zsh`.

Install these separately when needed: Zellij, lazygit, Yazi, act, Hunk,
Glow, Herdr, uv, Typst, resvg, Ghostty, extra fonts, browsers and Tailscale.
Use each project's official Debian instructions or release binaries.
These are not silently fetched by bootstrap. Existing Neovim plugins may
require newer Neovim than Debian supplies; check LazyVim's requirements
before using this config on a fresh machine.

Keep runtime versions per project: nvm for Node (the shell loads
`~/.nvm/nvm.sh` if present), or an optional Nix dev shell. Install Go and
pnpm to match your projects. No Nix or Home Manager is needed for dotfiles.

Private settings belong in `~/.zshrc.local` or
`~/.config/zsh/private.zsh`, never in this repository.
