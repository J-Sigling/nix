{
  # User packages. Old home/siglaz/packages.nix.
  # `pkgsUnstable` is forwarded here from the NixOS side via
  # home-manager.extraSpecialArgs.
  pkgs,
  pkgsUnstable,
  ...
}:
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
