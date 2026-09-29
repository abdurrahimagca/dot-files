{
  apo-mac = {
    system = "aarch64-darwin";
    username = "apo";
    homeDirectory = "/Users/apo";
    modules = [ ./mac.nix {
      apo.documents.enable = true;
      apo.media.enable = true;
      # Existing Mac GUI/font installs are declared in Brewfile.
      apo.fonts.enable = false;
      apo.ghostty.enable = false;
      apo.plantuml.enable = false;
      apo.latex.enable = false;
      apo.zellijWeb.enable = true;
    } ];
  };
  apo-linux = {
    system = "x86_64-linux";
    username = "apo";
    homeDirectory = "/home/apo";
    modules = [ {
      apo.documents.enable = true;
      apo.media.enable = true;
      apo.fonts.enable = true;
      apo.ghostty.enable = true;
    } ];
  };
  apo-linux-arm = {
    system = "aarch64-linux";
    username = "apo";
    homeDirectory = "/home/apo";
    modules = [ {
      apo.documents.enable = true;
      apo.media.enable = true;
      apo.fonts.enable = true;
      apo.ghostty.enable = true;
    } ];
  };
}
