{
  # Music production: REAPER plus yabridge for the Windows Neural DSP plugins.
  #
  # This is a plain Home Manager module (see modules/home.nix for why they are
  # not flake.modules.homeManager entries). It is imported by path from
  # modules/nixos/home.nix.
  #
  # Wine 11 (from nixpkgs-unstable). PACE/iLok License Support 6.x refuses to
  # install on Wine 9.21/10.x: its custom actions call
  # advapi32.SystemFunction036, which those builds do not implement, and its
  # MSI requires the host to report Windows 10 (`VersionNT >= 1000`) rather
  # than the 6.3 those builds report to unmanifested processes.
  #
  # The plugin *bridge* is still yabridge 5.1.1 from nixpkgs, which is built
  # against its own Wine 9.21 and hardcodes that loader in the host binaries.
  # That is intentional for now: installers get Wine 11, plugins keep the
  # combination that nixpkgs' yabridge is known-good with. Moving the plugins
  # to Wine 11 needs yabridge master (GUI embedding fix), which is a separate
  # packaging job because the nixpkgs patches do not apply to master.
  pkgs,
  pkgsUnstable,
  ...
}:
let
  # Wine used for installers only (iLok, Neural DSP .exe files).
  wine = pkgsUnstable.wineWow64Packages.staging;

  # Always talk to the same Wine prefix. Creating a new prefix produces a new
  # iLok machine ID and can consume an activation slot, so accidental prefixes
  # are expensive.
  wine-neuraldsp = pkgs.writeShellScriptBin "wine-neuraldsp" ''
    if [ -z "''${WINEPREFIX:-}" ]; then
      export WINEPREFIX="$HOME/.wine-neuraldsp"
    fi
    exec ${wine}/bin/wine "$@"
  '';
in
{
  home.packages = [
    pkgs.reaper
    pkgs.yabridge
    pkgs.yabridgectl
    wine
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
