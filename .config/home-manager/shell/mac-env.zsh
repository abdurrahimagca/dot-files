# Retain unmigrated apps and toolchains without overriding Nix packages.
export NVM_DIR="$HOME/.nvm"
export HOMEBREW_NO_ANALYTICS=1
export HOMEBREW_NO_ENV_HINTS=1

path+=(/opt/homebrew/bin /opt/homebrew/sbin
  /opt/homebrew/opt/postgresql@17/bin
  "$HOME/.orbstack/bin" "$HOME/.lmstudio/bin"
  "$HOME/.yuzudraw/bin" /Applications/Obsidian.app/Contents/MacOS)

if [[ -d /Volumes/ssd ]]; then
  export ANDROID_HOME=/Volumes/ssd/andorid
  export GOCACHE=/Volumes/ssd/go/build
  export GOMODCACHE=/Volumes/ssd/go/mod
  export OLLAMA_MODELS=/Volumes/ssd/ollama-models
  export BUN_INSTALL=/Volumes/ssd/bun
  export PNPM_HOME=/Volumes/ssd/pnpm-global/bin
  export NPM_CONFIG_CACHE=/Volumes/ssd/npm-cache
  export HOMEBREW_CACHE=/Volumes/ssd/brew/cache
  export HOMEBREW_LOGS=/Volumes/ssd/brew/logs
  export HOMEBREW_TEMP=/Volumes/ssd/brew/temp
  export HOMEBREW_CASK_OPTS=--appdir=/Volumes/ssd/Applications
  path+=("$BUN_INSTALL/bin"
    /Volumes/ssd/dev/flutter/bin "$PNPM_HOME"
    "$ANDROID_HOME/platform-tools" "$ANDROID_HOME/emulator" "$ANDROID_HOME/tools")
fi
path=("${APO_NIX_PROFILE:-$HOME/.nix-profile}/bin" "$HOME/.local/bin" $path)
