# dotfiles

Bare git repo at `~/.dotfiles`, work-tree is `$HOME`.

The Nix terminal setup lives in `~/.config/home-manager/`. Its `flake.lock` pins
package versions. Edit shell settings there, then run
`~/.config/home-manager/scripts/switch.sh`. Do not edit or commit the generated
`~/.zshrc`, `~/.zshenv`, or `~/.zprofile` directly.

Git, Neovim, and Helix configs remain editable at their usual paths;
they link to sources under `~/.config/home-manager/config/`. Stage those source
files. Ghostty loads editable preferences from
`~/.config/home-manager/config/ghostty.conf` and `ghostty-macos.conf`.
Edit Zellij's source at `~/.config/home-manager/config/zellij.kdl` and
apply again. Other tracked configs stay at their original locations.

## Daily use

```sh
dots                      # status (only tracked files, never all of $HOME)
dota ~/.config/home-manager # stage Nix config and editable sources
dotc "add fzf keybinds"   # commit
dotp                      # push
dotl                      # last 20 commits
```

`dot` is raw git with the right flags, so anything works: `dot diff`,
`dot restore`, `dot log -p ~/.zshrc`.

## Adding a new config

```sh
dota ~/.config/foo && dotc "track foo" && dotp
```

## New machine

```sh
git clone --bare git@github.com:abdurrahimagca/dot-files.git ~/.dotfiles
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dot config status.showUntrackedFiles no
dot config core.excludesFile "$HOME/.dotfiles-ignore"
dot checkout main          # will refuse if it would clobber existing files
# After installing Nix, on the configured Apple Silicon Mac profile:
~/.config/home-manager/scripts/switch.sh
```

If checkout complains about existing files, move them aside and retry.

## Secrets

Never committed. They go in `~/.zshrc.local` or `~/.config/zsh/private.zsh`,
both excluded by `.dotfiles-ignore` and sourced at runtime. On a new machine,
recreate these local files separately. They are not copied into the Nix store.

`~/.dotfiles-ignore` also blocks `.ssh/`, `.aws/`, `.gnupg/`, `*.pem`,
`*_history`, `node_modules/` and similar.

## Partially tracked

`~/.config/herdr` holds ~6MB of logs, sockets and session history alongside
its config. `.dotfiles-ignore` excludes the directory and re-includes only
`config.toml`. Same pattern works for any app that mixes config with state.

## Deliberately not tracked

- `~/.config/sketchybar` — untracked on request; files still on disk
- `~/.config/opencode` — contains a committed `node_modules`
- `~/.claude.json` — holds credentials

## nvim history

`~/.config/nvim` used to be its own git repo (7 commits, no remote). It was
absorbed into this repo, so those commits no longer live in
`~/.config/nvim/.git`. The full history is preserved at:

    ~/.dotfiles-backups/nvim-history-20260730.bundle

To get it back: `git clone ~/.dotfiles-backups/nvim-history-20260730.bundle nvim-old`

That bundle is outside the work-tree and is NOT itself backed up. Copy it
somewhere durable if those commits matter.
