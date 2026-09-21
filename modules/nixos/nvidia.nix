{
  # NVIDIA-specific configuration, only imported by the `snake` host.
  # Old modules/nvidia.nix.
  ...
}:
{
  flake.modules.nixos.nvidia = { config, ... }: {
    # Enable OpenGL
    hardware.opengl = {
      enable = true;
      driSupport32Bit = true;
    };

    # Load nvidia driver
    services.xserver.videoDrivers = [ "nvidia" ];

    hardware.nvidia = {
      modesetting.enable = true;
      powerManagement.enable = false;
      open = false;
      nvidiaSettings = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
    };

    # Environment variables for Wayland
    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
      WLR_NO_HARDWARE_CURSORS = "1";
    };
  };
}
