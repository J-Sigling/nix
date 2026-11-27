{
  # Music production: REAPER plus yabridge for the Windows Neural DSP plugins.
  #
  # This is a plain Home Manager module (see modules/home.nix for why they are
  # not flake.modules.homeManager entries). It is imported by path from
  # modules/nixos/home.nix.
  #
  # Wine is deliberately the `yabridge` variant: yabridge 5.1.1 does not work
  # with Wine 9.22+ or 10.x, so `pkgs.wine` / `wineWow64Packages.stable` (10.0)
  # and `wineWow64Packages.staging` (10.20) are the wrong choice here.
  # `wineWowPackages.yabridge` is the exact build nixpkgs' yabridge is compiled
  # against, so this adds no second Wine to the store; it just gives us the
  # `wine` command for installers.
  pkgs,
  ...
}:
let
  # Always talk to the same Wine prefix. Creating a new prefix produces a new
  # iLok machine ID and can consume an activation slot, so accidental prefixes
  # are expensive.
  wine-neuraldsp = pkgs.writeShellScriptBin "wine-neuraldsp" ''
    if [ -z "''${WINEPREFIX:-}" ]; then
      export WINEPREFIX="$HOME/.wine-neuraldsp"
    fi
    exec ${pkgs.wineWowPackages.yabridge}/bin/wine "$@"
  '';
in
{
  home.packages = with pkgs; [
    reaper
    yabridge
    yabridgectl
    wineWowPackages.yabridge
    wine-neuraldsp
  ];

  # REAPER's FX window intercepts drag-and-drop before yabridge sees it.
  # Everything is configured through this one TOML file; yabridgectl manages
  # the actual plugin wrappers under ~/.vst3/yabridge.
  home.file.".vst3/yabridge/yabridge.toml" = {
    force = true;
    text = ''
      # Matches every bridged plugin.
      ["*"]
      editor_force_dnd = true
    '';
  };

  # Keep the plugin bridge and the Wine prefix out of the Nix store and out of
  # Git:
  #   ~/.wine-neuraldsp                       installers, PACE/iLok, plugins
  #   ~/.vst3/yabridge                        generated wrappers
  #   ~/.config/REAPER/reaper-license.rk      REAPER licence (never commit)
  #
  # See docs/07-reaper-and-neural-dsp.md for the one-time setup and the
  # per-song repository template.
}
