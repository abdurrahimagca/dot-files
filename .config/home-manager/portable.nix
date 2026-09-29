{ config, lib, pkgs, nvmSrc, ... }:
let
  cfg = config.apo;
  sets = import ./package-sets.nix { inherit pkgs; };
in {
  options.apo = {
    documents.enable = lib.mkEnableOption "document conversion, PDF tools, typesetting, and OCR";
    media.enable = lib.mkEnableOption "image, video, SVG, WebP, and Graphviz tools";
    fonts.enable = lib.mkEnableOption "the portable font collection";
    ghostty.enable = lib.mkEnableOption "the Linux Ghostty application";
    plantuml.enable = lib.mkEnableOption "PlantUML (includes a Java runtime)";
    latex.enable = lib.mkEnableOption "the small TeX Live distribution";
    zellijWeb.enable = lib.mkEnableOption "this machine's Zellij web sharing with local TLS certificates";
  };
  config = {
    assertions = [ {
      assertion = !cfg.ghostty.enable || pkgs.stdenv.hostPlatform.isLinux;
      message = "Nixpkgs Ghostty is Linux-only; use the declared Brewfile on macOS.";
    } ];
    home.packages =
      lib.optionals cfg.documents.enable sets.documents
      ++ lib.optionals cfg.media.enable sets.media
      ++ lib.optionals cfg.fonts.enable sets.fonts
      ++ lib.optionals cfg.plantuml.enable sets.plantuml
      ++ lib.optionals cfg.latex.enable sets.latex
      ++ lib.optional cfg.ghostty.enable pkgs.ghostty;
    fonts.fontconfig.enable = cfg.fonts.enable && pkgs.stdenv.hostPlatform.isLinux;
    programs.zsh.initContent = lib.mkOrder 1400 (import ./shell/nvm.nix { inherit nvmSrc pkgs; });
  };
}
