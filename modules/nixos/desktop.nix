{
  # Desktop / Wayland stack: old modules/desktop.nix.
  ...
}:
{
  flake.modules.nixos.desktop = { ... }: {
    # X11 keyboard layout
    services.xserver = {
      enable = true;
      xkb = {
        layout = "se";
        variant = "";
      };
    };

    # Hyprland
    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
    };

    # Networking applet
    programs.nm-applet.enable = true;

    # Bluetooth program
    services.blueman.enable = true;
  };
}
