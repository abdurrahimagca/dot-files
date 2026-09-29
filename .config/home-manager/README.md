# Apo's Nix terminal setup

Status: installed and activated on 2026-09-29; Nix store is on internal storage.

Verified: clean login and non-login shell command resolution, GitHub login,
Ghostty configuration, Neovim startup, Zellij configuration, a Go program,
Node execution, and a Python virtual environment with pip. Initial runtime
versions are Node 26.10.0, Python 3.14.7, and Go 1.26.7. The environment closure
is about 2.7 GiB; the initial Nix volume including build inputs is about 3.8 GiB.

Packages: zsh, Git, gh, ripgrep, fd, bat, jq, fzf, zoxide, Neovim,
Helix, tmux, Zellij, lazygit, yazi, Go 1.26, Node 26 (with npm), pnpm,
Python 3.14, and uv. `flake.lock` pins Nixpkgs and Home Manager.

## Apply

Install upstream multi-user Nix on the internal disk first. Then:

```sh
~/.config/home-manager/scripts/build.sh
~/.config/home-manager/scripts/switch.sh
```

`build.sh` makes no changes to the active shell or application configuration.
`switch.sh` builds and activates, backing up conflicting files with a timestamped
`.pre-nix-*` suffix. Existing Homebrew installations remain available.

Open a new Ghostty window after activation. Ghostty is configured to launch Nix's
zsh. The macOS account login shell is not changed by this user-level setup.

Verify a fresh interactive login shell:

```sh
~/.nix-profile/bin/zsh -lic 'source ~/.config/home-manager/scripts/verify.zsh'
```

## Edit

- `packages.nix`: package selection and runtime version families.
- `home.nix`: Home Manager and shared shell settings.
- `mac.nix` and `shell/mac-env.zsh`: this Mac's SSD, SDK, and Homebrew fallback paths.
- `shell/interactive.zsh`: aliases, prompt initialization, local integrations.
- `config/`: preserved app configurations.

Neovim, Helix, Ghostty, and Git use writable symlinks back into `config/`.
Edits through their usual paths update these source files immediately.
Zellij's config is generated from `config/zellij.kdl`; apply again after editing it.
The `@HOME@` placeholder resolves to the configured home directory.
Existing Zellij certificates remain local and are not included here.
Java and .NET are intentionally omitted; their existing installations are untouched.

The current Git identity and settings are preserved; the credential helper uses
`gh` from PATH instead of `/opt/homebrew/bin/gh`.

Nix's Node is the default. Calling `nvm use ...` explicitly still selects an
existing nvm environment for the current session. Python projects should use a
virtual environment or uv; do not install packages into the Nix store with pip.

## Private state

`~/.zshrc.local` and `~/.config/zsh/private.zsh` are sourced at runtime and are
not inputs to Nix. The latter preserves the existing `claudex` alias. Do not
commit either file. GitHub authentication, SSH keys, Codex/Claude state, histories,
and Zellij certificate keys are not copied into this configuration.

Original configs were backed up under:
`~/.local/state/nix-migration/20260929-180759/`.
The backup contains private shell configuration and must remain local.

## GitHub and other computers

Track this directory as `.config/home-manager/` in the existing bare dotfiles repo.
Generated `.zshrc`, `.zshenv`, `.zprofile`, `.gitconfig`, and managed application
paths are outputs; their editable sources are tracked here instead.

The `apo-mac` profile currently targets Apple Silicon and `/Users/apo`. For another
user or machine, add a Home Manager profile with its username/home directory;
include `mac.nix` only when its machine-specific paths are appropriate.
The flake also provides development shells for ARM/Intel macOS and Linux:

```sh
nix --extra-experimental-features 'nix-command flakes' develop path:.
```

Those shells provide tools without applying the home configuration. They do not
transfer credentials, install macOS apps, or recreate personal data.

## Updates and disk use

```sh
cd ~/.config/home-manager
nix --extra-experimental-features 'nix-command flakes' flake update
./scripts/switch.sh
```

Inspect `home-manager generations` before removing older generations. Garbage
collection only removes unreferenced store paths; retained generations keep their
packages. No automatic cleanup is enabled during this initial migration.
