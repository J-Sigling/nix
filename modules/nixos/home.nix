{
  # Home Manager integration for the `siglaz` user: old configuration.nix's
  # `home-manager.*` block. Published as flake.modules.nixos.home.
  #
  # The per-user feature modules are plain Home Manager modules under
  # modules/_home and are imported by path here. They are also published by
  # name in modules/home.nix, but path imports preserve the exact module merge
  # order of the original configuration (see modules/home.nix for details).
  #
  # pkgs-unstable is brought in as a module so the `pkgsUnstable` argument is
  # available here without `specialArgs`.
  self,
  inputs,
  ...
}:
{
  flake.modules.nixos.home = { pkgsUnstable, ... }: {
    imports = [
      self.modules.nixos.pkgs-unstable
    ];

    home-manager.useGlobalPkgs = true;
    home-manager.extraSpecialArgs = { inherit pkgsUnstable inputs; };

    home-manager.users.siglaz.imports = [
      ../_home/common.nix
      ../_home/packages.nix
      ../_home/hyprland.nix
      ../_home/noctalia.nix
      ../_home/music.nix
    ];
  };
}
