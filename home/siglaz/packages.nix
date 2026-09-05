{ pkgs, pkgsUnstable, ... }:

{
  home.packages = with pkgs; [
    brave
    discord
    spotify
    libreoffice-fresh
    hunspell
    hunspellDicts.uk_UA
    jetbrains-toolbox
    networkmanagerapplet
    pavucontrol
    claude-code
    unrar
    unzip
    cameractrls-gtk4
    zed-editor
  ]
  ++ (with pkgsUnstable; [
    opencode
  ]);
}
