# dotfiles

Bare git repo at `~/.dotfiles`, work-tree is `$HOME`.

Plain configs live in `~/.config/dotfiles/`:

- `common/`: zsh, Git, Neovim, Helix, Ghostty and Zellij preferences.
- `macos/`: Homebrew package snapshot, macOS paths and Ghostty settings.
- `debian/`: apt baseline and bootstrap instructions for Debian 13+.
- `install.py`: links shared configs and writes the small platform-specific configs.

Home Manager is retired. No Nix evaluation or build is needed to edit your
shell or editor settings. Existing unrelated configs stay at their normal paths.

## Apply configs

```sh
python3 ~/.config/dotfiles/install.py
```

This backs up replaced files under `~/.dotfiles-backups/native-<timestamp>/`.
Shell/editor configs are ordinary editable symlinks to `common/`.
After editing Ghostty or Zellij source settings, rerun the installer.
Open a fresh terminal to load shell changes. Ghostty launches `/bin/zsh -l`.
The Mac keeps its existing Zellij TLS config; other machines default to sharing off.

## Daily use

```sh
dots                              # tracked-file status
dota ~/.config/dotfiles README-dotfiles.md .dotfiles-ignore
dotc "update native dotfiles"
dotp
dotl
```

`dot` is Git with the bare repo and home work-tree flags. Untracked files are
hidden, so explicitly stage new config sources when adding them.
For the initial migration, also stage removed Nix files with
`dot add -u -- .config/home-manager`.

## New machine

```sh
git clone --bare git@github.com:abdurrahimagca/dot-files.git ~/.dotfiles
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
dot config status.showUntrackedFiles no
dot config core.excludesFile "$HOME/.dotfiles-ignore"
dot checkout main
```

If checkout would clobber files, move those files aside and retry.

macOS: install Homebrew, review `~/.config/dotfiles/macos/Brewfile`, then:

```sh
brew bundle --file="$HOME/.config/dotfiles/macos/Brewfile"
python3 ~/.config/dotfiles/install.py
```

The Brewfile records this Mac's installed, explicitly requested packages;
local binaries such as uv and Herdr, nvm-installed runtimes, SDKs, and manually
installed apps remain separate. It is not a complete machine image.

Debian: follow `~/.config/dotfiles/debian/README.md`, then run its bootstrap.
The Debian setup has not been run on a Debian host yet.

## Optional project Nix

Nix remains installed, but its Home Manager package profile is excluded from
normal shell PATH. Homebrew/local tools are the Mac defaults; nvm selects
Node outside project Nix shells. `nix develop` can still select tools inside a
project. No dotfiles flake or Home Manager activation is required.

For services plus app processes, consider a project-local devenv configuration:
https://devenv.sh/processes/ . `devenv up` supervises local processes and services.
This can replace development Compose services that run natively on your OS.
It does not provide container isolation or make Linux-only images run on macOS.
Keep Compose where the image or Linux environment itself is needed.

## Rollback archive

The retired Home Manager sources and pre-migration documentation are saved in
`~/.dotfiles-backups/pre-native-<timestamp>/`; generated files and symlinks are
in `~/.dotfiles-backups/native-<timestamp>/`. The old Nix configuration also
remains in Git history. Nix profiles/store and the system daemon were left intact.
No packages were uninstalled. These backups are local and ignored by Git.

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
