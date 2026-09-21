{
  # Home Manager basics for the user. Old home/siglaz/common.nix.
  # This is a plain Home Manager module (not a flake-parts module); it is
  # published as `flake.modules.homeManager.common` by modules/home.nix.
  config,
  ...
}:
{
  home.stateVersion = "25.11";

  home.sessionPath = [
    "${config.home.homeDirectory}/.local/share/JetBrains/Toolbox/scripts"
  ];
}
