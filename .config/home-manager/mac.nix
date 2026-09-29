{ config, ... }: {
  # Machine-specific SDK/cache locations. Shared tools live in home.nix.
  programs.zsh.envExtra = builtins.readFile ./shell/mac-env.zsh;
  programs.zsh.shellAliases.nte = "cd /Volumes/ssd/obsidian/obsidian/0003_CLI/ && nvim";
  programs.zsh.profileExtra = ''
    [[ -f "$HOME/.orbstack/shell/init.zsh" ]] && source "$HOME/.orbstack/shell/init.zsh"
    path=("${config.home.profileDirectory}/bin" $path)
  '';
}
