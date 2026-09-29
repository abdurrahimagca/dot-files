# Apo's Nix terminal setup

Status: installed and activated on 2026-09-29; Nix store is on internal storage.

Verified: clean login and non-login shell command resolution, GitHub login,
Ghostty configuration, Neovim startup, Zellij configuration, a Go program,
Node execution, and a Python virtual environment with pip. Initial runtime
versions are Node 26.10.0, Python 3.14.7, and Go 1.26.7. The environment closure
was about 2.7 GiB before the additional document/media tools.

Packages: zsh, Git, gh, ripgrep, fd, bat, jq, fzf, zoxide, Neovim,
Helix, tmux, Zellij, lazygit, yazi, Go 1.26, Node 26 (with npm), pnpm,
Python 3.14, uv, act, Hunk, mosh, glow, and Herdr. `flake.lock` pins Nixpkgs,
Home Manager, upstream nvm, and the community Zen Browser flake.

The expanded Mac profile has also passed command-resolution/version checks for
act, Hunk, mosh, and glow; a Typst-to-PDF-to-text round trip; Pandoc conversion;
and English/Turkish OCR-data checks. nvm switching and `nvm exec` were tested
both with an existing Node 22 installation and an empty data directory. Linux
and NixOS declarations were evaluated, not runtime-tested on Linux hardware.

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

- `packages.nix`: always-on CLI tools and runtime version families.
- `package-sets.nix`: selectable documents, media, fonts, PlantUML, and LaTeX.
- `profiles.nix`: select those groups for each machine.
- `Brewfile`: macOS Ghostty, Vivaldi, Zen, fonts, and the existing Homebrew Tailscale CLI/daemon.
- `home.nix`: Home Manager and shared shell settings.
- `mac.nix` and `shell/mac-env.zsh`: this Mac's SSD, SDK, and Homebrew fallback paths.
- `shell/interactive.zsh`: aliases, prompt initialization, local integrations.
- `config/`: preserved app configurations.

Neovim, Helix, and Git use writable symlinks back into `config/`.
Edits through their usual paths update these source files immediately.
Ghostty loads editable preferences from `config/ghostty.conf`, plus
`config/ghostty-macos.conf` on macOS. Its generated launcher selects the correct
Nix profile even when Home Manager is integrated into NixOS.
Zellij's config is generated from `config/zellij.kdl`; apply again after editing it.
The `@HOME@` placeholder resolves to the configured home directory.
Existing Zellij certificates remain local and are not included here.
`apo.zellijWeb.enable` preserves this Mac's existing web-sharing configuration;
it defaults to false on other profiles until their local TLS setup is configured.
Java and .NET are omitted by default. The optional PlantUML group brings its own
Java runtime; it is disabled on this Mac. Existing installations are untouched.

The current Git identity and settings are preserved; the credential helper uses
`gh` from PATH instead of `/opt/homebrew/bin/gh`.

Nix's Node is the default. nvm is lazy-loaded from the pinned upstream source
in the Nix store, independently of Homebrew. `nvm use ...` selects a version for
the current session. Downloaded Node versions remain in mutable `$NVM_DIR`
(default `~/.nvm`); those downloads are not pinned by `flake.lock`. Python projects should use a
virtual environment or uv; do not install packages into the Nix store with pip.

The small package in `shell/nvm.nix` redirects upstream's `nvm-exec` lookup to
its immutable helper in the store. No Homebrew-backed scripts or bootstrap
checkout under `~/.nvm` are required for `nvm exec` or `nvm run`.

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

Profiles in `profiles.nix`:

| Profile | Platform | Default groups |
|---|---|---|
| `apo-mac` | Apple Silicon macOS | CLI, documents, media; existing GUI/fonts via Brewfile |
| `apo-linux` | x86_64 Linux/NixOS | CLI, documents, media, fonts, Ghostty, Vivaldi, Zen, Tailscale CLI |
| `apo-linux-arm` | aarch64 Linux/NixOS | CLI, documents, media, fonts, Ghostty, Vivaldi, Zen, Tailscale CLI |

Build/switch scripts auto-select these based on the running OS and architecture.
Set `APO_PROFILE=profile-name` to select another entry. For another username,
edit the profile's `username` and `homeDirectory` first. The source checkout must
live at `~/.config/home-manager/` because writable config links reference it.

Selection uses these switches in a profile (or in a Home Manager configuration):

```nix
apo.documents.enable = true; # pandoc, typst, PDF utilities, Tesseract/all languages
apo.media.enable = true;     # ffmpeg, ImageMagick, SVG/WebP tools, Graphviz
apo.fonts.enable = true;     # Fira Code, Iosevka, Monaspace, JetBrains/Symbols Nerd Fonts
apo.ghostty.enable = true;   # Nixpkgs application, Linux only
apo.browsers.vivaldi.enable = true; # Nixpkgs, Linux only
apo.browsers.zen.enable = true;     # pinned community flake, Linux only
apo.tailscale.enable = true;        # Linux CLI; system daemon configured separately
apo.plantuml.enable = false; # optional, requires Java
apo.latex.enable = false;    # optional, small TeX Live distribution
```

On macOS, GUI apps and fonts can be provisioned with:

```sh
brew bundle --file="$HOME/.config/home-manager/Brewfile"
```

The Brewfile declares current app/font choices; unlike `flake.lock`, it does not
pin their versions. Mac fonts can alternatively be selected through
`apo.fonts.enable`; avoid enabling duplicate Homebrew and Nix copies.

Herdr is provided by Nixpkgs on macOS and Linux. Its configuration, sessions,
sockets, and existing running server are left alone. The config already tracked
at `~/.config/herdr/config.toml` stays separate from generated Home Manager files.

Vivaldi comes from Nixpkgs; Zen comes from the pinned
[youwen5/zen-browser-flake](https://github.com/youwen5/zen-browser-flake), which
packages upstream browser binaries for Linux. Browser profiles, passwords,
cookies, and sync state are not included in these declarations. Mac browsers
remain their existing native apps, with installation choices recorded in Brewfile.

Tailscale on this Mac remains the existing Homebrew CLI/daemon (`brew "tailscale"`),
now declared in Brewfile. The standalone `tailscale-app` cask is a different
variant; do not install both as part of this setup. On Linux, the Home Manager
flag installs the CLI only. For NixOS, import `nixosModules.tailscale` at system
level to enable the daemon, then authenticate that machine separately. On other
Linux distributions, provision the system daemon using that distribution's
Tailscale installation instructions. No authentication keys, VPN state, subnet
routes, exit-node settings, or Tailscale SSH settings are declared here.

For NixOS, import the flake's `homeManagerModules.default` into your Home Manager
user configuration, set `home.username` / `home.homeDirectory`, and choose the
same switches above. This is a user configuration, not a complete NixOS OS image.
Vivaldi requires a narrowly scoped unfree allowance, already set in the standalone
profiles. With NixOS `home-manager.useGlobalPkgs = true`, set this at system level:

```nix
nixpkgs.config.allowUnfreePredicate = package: lib.getName package == "vivaldi";
```

If using nvm's downloaded Linux Node binaries, also import the optional system
module `nixosModules.nvm-compat` in your NixOS configuration. It enables `nix-ld`
for their non-Nix dynamic loader. Alternatively use Nix-provided Node versions
in project shells. macOS and conventional Linux do not need this NixOS module.

Temporary tool environments for Apple Silicon macOS and ARM/Intel Linux are also declared:

```sh
cd ~/.config/home-manager
nix develop path:.             # CLI tools, runtimes, and lazy-loaded nvm
nix develop path:.#documents   # document tools only
nix develop path:.#media       # image/video/SVG tools only
```

Package support still depends on platform; declarations are not a promise that
every package builds on every OS. The pinned Nixpkgs 26.11 branch dropped Intel
macOS support; an Intel Mac needs a separate configuration pinned to the older
26.05 Darwin branch. Native Windows is outside this setup; use Linux
under WSL. `act` needs a Docker-compatible engine (OrbStack on this Mac); this
configuration does not provision a container engine on other machines. Credentials,
SDK data, private aliases, and Zellij TLS certificates stay machine-local.

## Updates and disk use

```sh
cd ~/.config/home-manager
nix --extra-experimental-features 'nix-command flakes' flake update
./scripts/switch.sh
```

Inspect `home-manager generations` before removing older generations. Garbage
collection only removes unreferenced store paths; retained generations keep their
packages. No automatic cleanup is enabled during this initial migration.
