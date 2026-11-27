{
  # The bundle of features every one of our hosts shares. A host only imports
  # `base` (plus anything machine-specific), which is what keeps host files
  # small. Equivalent to the old hosts/configuration.nix, minus the parts that
  # are genuinely per-machine (hostname, hardware).
  self,
  ...
}:
{
  flake.modules.nixos.base = {
    imports = [
      self.modules.nixos.common
      self.modules.nixos.audio
      self.modules.nixos.desktop
      self.modules.nixos.greetd
      self.modules.nixos.siglaz
      self.modules.nixos.home
    ];

    # Bootloader
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # System version
    system.stateVersion = "25.11";
  };
}
