{
  # Gaming on the desktop: Steam + Proton for Windows titles (Path of Exile 2
  # included), plus the usual SteamOS-style helpers.
  #
  # Only the `snake` host imports this. The laptop doesn't need the gaming
  # stack, and Steam drags in a sizeable closure (its own runtime, 32-bit
  # libraries, Proton builds).
  #
  # Steam runs games inside Valve's own FHS/pressure-vessel sandbox, so nothing
  # here needs nix-ld: the only host requirements are working 32-bit graphics
  # and Vulkan, both supplied by modules/nixos/nvidia.nix.
  ...
}:
{
  flake.modules.nixos.gaming = { pkgs, ... }: {
    programs.steam.enable = true;

    # GameMode: temporarily raises CPU/GPU priority while a game runs. Opt in
    # per game with `gamemoderun %command%`.
    programs.gamemode.enable = true;

    # Launch-option helpers. Typical use:
    #   gamescope -W 2560 -H 1440 -f -- mangohud %command%
    #
    # protonup-qt installs GE-Proton builds next to Steam's own Proton
    # versions, for the rare title that needs a community build first.
    environment.systemPackages = with pkgs; [
      gamescope
      mangohud
      protonup-qt
    ];
  };
}
