{ ... }: {
  # Machine-specific SDK/cache locations. Shared tools live in home.nix.
  programs.zsh.envExtra = builtins.readFile ./shell/mac-env.zsh;
  programs.zsh.profileExtra = ''
    [[ -f "$HOME/.orbstack/shell/init.zsh" ]] && source "$HOME/.orbstack/shell/init.zsh"
    path=("$HOME/.nix-profile/bin" $path)
  '';
}
