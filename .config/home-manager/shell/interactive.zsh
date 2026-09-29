# Preserve your aliases and prompt.
alias ..='cd ..'
alias ...='cd ../..'
alias c=clear
alias h='cd ~'
alias v=nvim
alias lg=lazygit
alias j=z
alias ga='git add'
alias gc='git commit -m'
alias gb='git branch'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gsw='git switch'
alias gf='git fetch'
alias gp='git pull'
alias gmp='git checkout main && git pull'
alias gs='git status'
alias dot='git --git-dir=$HOME/.dotfiles --work-tree=$HOME'
alias dots='dot status'
alias dota='dot add'
alias dotc='dot commit -m'
alias dotp='dot push'
alias dotl='dot log --oneline -20'
alias cc='claude --dangerously-skip-permissions'
alias cc45='claude --effort max --model claude-opus-4-5-20251101 --dangerously-skip-permissions'
alias cr=tuicr
alias nte='cd /Volumes/ssd/obsidian/obsidian/0003_CLI/ && nvim'

# Explicit nvm use remains available, but opening a shell uses Nix's Node.
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  nvm() {
    unfunction nvm
    source "$NVM_DIR/nvm.sh" --no-use
    nvm "$@"
  }
fi

[[ -s "$BUN_INSTALL/_bun" ]] && source "$BUN_INSTALL/_bun"
[[ -f "$HOME/.zsh/aphrodite.zsh-theme" ]] && source "$HOME/.zsh/aphrodite.zsh-theme"
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
[[ -f "$HOME/.config/zsh/private.zsh" ]] && source "$HOME/.config/zsh/private.zsh"
if command -v wt >/dev/null 2>&1; then
  eval "$(command wt config shell init zsh)"
fi

# These first-slice tools always default to Nix after other integrations.
typeset -U path
path=("$HOME/.nix-profile/bin" "$HOME/.local/bin" $path)
export PATH
