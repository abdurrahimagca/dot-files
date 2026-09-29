{ config, lib, pkgs, ... }:
let
  # Keep editor configs writable, including Neovim's lazy-lock.json.
  sourceRoot = "${config.home.homeDirectory}/.config/home-manager";
  editable = path: config.lib.file.mkOutOfStoreSymlink "${sourceRoot}/${path}";
in {
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;
  xdg.enable = true;
  home.packages = import ./packages.nix { inherit pkgs; };
  home.sessionVariables.EDITOR = "nvim";
  xdg.configFile."nix/nix.conf".text = ''
    experimental-features = nix-command flakes
  '';

  home.file.".gitconfig".source = editable "config/gitconfig";
  home.file.".zsh/aphrodite.zsh-theme".source = ./config/aphrodite.zsh-theme;
  xdg.configFile."nvim".source = editable "config/nvim";
  xdg.configFile."helix".source = editable "config/helix";
  xdg.configFile."ghostty/config".source = editable "config/ghostty.conf";
  # Certificate files stay in the existing local certs directory.
  xdg.configFile."zellij/config.kdl".text =
    lib.replaceStrings [ "@HOME@" ] [ config.home.homeDirectory ]
      (builtins.readFile ./config/zellij.kdl);

  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    enableCompletion = true;
    autosuggestion.enable = true;
    history = {
      path = "${config.home.homeDirectory}/.zsh_history";
      size = 50000;
      save = 50000;
      extended = true;
      ignoreAllDups = true;
      ignoreDups = true;
      ignoreSpace = true;
      share = true;
    };
    setOptions = [ "HIST_FIND_NO_DUPS" "HIST_REDUCE_BLANKS" "INC_APPEND_HISTORY" "NO_HASH_DIRS" "PROMPT_SUBST" ];
    envExtra = builtins.readFile ./shell/env.zsh;
    profileExtra = ''
      # macOS path_helper runs before this file; restore Nix's precedence.
      typeset -U path
      path=("$HOME/.nix-profile/bin" $path)
    '';
    initContent = lib.mkMerge [
      (lib.mkOrder 550 ''
        [[ -d "$HOME/.docker/completions" ]] && fpath=("$HOME/.docker/completions" $fpath)
      '')
      (lib.mkOrder 1500 (builtins.readFile ./shell/interactive.zsh))
    ];
  };
  programs.fzf = { enable = true; enableZshIntegration = true; };
  programs.zoxide = { enable = true; enableZshIntegration = true; };
}
