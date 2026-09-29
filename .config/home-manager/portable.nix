{ config, lib, pkgs, nvmSrc, zenBrowser, ... }:
let
  cfg = config.apo;
  sets = import ./package-sets.nix { inherit pkgs; };
in {
  options.apo = {
    documents.enable = lib.mkEnableOption "document conversion, PDF tools, typesetting, and OCR";
    media.enable = lib.mkEnableOption "image, video, SVG, WebP, and Graphviz tools";
    fonts.enable = lib.mkEnableOption "the portable font collection";
    ghostty.enable = lib.mkEnableOption "the Linux Ghostty application";
    browsers.vivaldi.enable = lib.mkEnableOption "Vivaldi on Linux";
    browsers.zen.enable = lib.mkEnableOption "Zen Browser on Linux";
    tailscale.enable = lib.mkEnableOption "the Tailscale CLI on Linux (daemon provisioned separately)";
    plantuml.enable = lib.mkEnableOption "PlantUML (includes a Java runtime)";
    latex.enable = lib.mkEnableOption "the small TeX Live distribution";
    zellijWeb.enable = lib.mkEnableOption "this machine's Zellij web sharing with local TLS certificates";
  };
  config = {
    assertions = [ {
      assertion = !cfg.ghostty.enable || pkgs.stdenv.hostPlatform.isLinux;
      message = "Nixpkgs Ghostty is Linux-only; use the declared Brewfile on macOS.";
    } {
      assertion = !cfg.tailscale.enable || pkgs.stdenv.hostPlatform.isLinux;
      message = "Keep this Mac's Tailscale CLI/daemon under its declared Homebrew installation.";
    } {
      assertion = !(cfg.browsers.vivaldi.enable || cfg.browsers.zen.enable)
        || pkgs.stdenv.hostPlatform.isLinux;
      message = "Use Brewfile for Vivaldi and Zen on macOS; browser Nix packages here target Linux.";
    } ];
    home.packages =
      lib.optionals cfg.documents.enable sets.documents
      ++ lib.optionals cfg.media.enable sets.media
      ++ lib.optionals cfg.fonts.enable sets.fonts
      ++ lib.optionals cfg.plantuml.enable sets.plantuml
      ++ lib.optionals cfg.latex.enable sets.latex
      ++ lib.optional cfg.ghostty.enable pkgs.ghostty
      ++ lib.optional cfg.browsers.vivaldi.enable pkgs.vivaldi
      ++ lib.optional cfg.browsers.zen.enable
        zenBrowser.packages.${pkgs.stdenv.hostPlatform.system}.default
      ++ lib.optional cfg.tailscale.enable pkgs.tailscale;
    fonts.fontconfig.enable = cfg.fonts.enable && pkgs.stdenv.hostPlatform.isLinux;
    programs.zsh.initContent = lib.mkOrder 1400 (import ./shell/nvm.nix { inherit nvmSrc pkgs; });
  };
}
