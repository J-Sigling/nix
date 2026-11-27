{
  # The primary user account. Old modules/users/siglaz.nix.
  ...
}:
{
  flake.modules.nixos.siglaz = { ... }: {
    users.users.siglaz = {
      isNormalUser = true;
      description = "Jacob Sigling";
      extraGroups = [
        "networkmanager"
        "wheel"
        "tty"
        "dialout"
        "docker"
        "video"
        "realtime"
      ];
    };
  };
}
