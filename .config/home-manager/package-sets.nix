{ pkgs }:
{
  documents = with pkgs; [ pandoc typst poppler-utils tesseract ];
  media = with pkgs; [ ffmpeg imagemagick librsvg resvg libwebp graphviz ];
  fonts = with pkgs; [
    fira-code iosevka monaspace
    nerd-fonts.jetbrains-mono nerd-fonts.symbols-only
  ];
  # Selectable separately: these introduce Java or a larger TeX installation.
  plantuml = [ pkgs.plantuml ];
  latex = [ pkgs.texliveSmall ];
}
