{
  description = "REAPER song project";

  # Pin nixpkgs so the song keeps the same REAPER version.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      # Free drum kit for DrumGizmo (kick, snare, hats, toms, cymbals plus
      # ambient mics). The archive is hash-pinned so nix fetches and verifies
      # it; unpacking is a local step, which keeps the hash the flat-file one
      # (fetchzip would want a hash of the unpacked tree instead).
      drumgizmoKitSrc = pkgs.fetchurl {
        url = "https://drumgizmo.org/kits/DRSKit/drskit_minimal-1.0.tar.gz";
        name = "drskit_minimal-1.0.tar.gz";
        hash = "sha256-e1qX/nXtou4j6e3DLT5fQOS/OBXEPP0Hlp5PVGozme0=";
      };

      drumgizmoKit = pkgs.runCommand "drumgizmo-drskit-minimal-1.0" { } ''
        mkdir -p $out
        tar xf ${drumgizmoKitSrc} -C $out --strip-components=1
      '';
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          reaper
          git
          drumgizmo
        ];

        # PipeWire's JACK client must come before REAPER's bundled libjack2.
        LD_LIBRARY_PATH = "${pkgs.pipewire.jack}/lib";

        # REAPER only scans $LV2_PATH and a few fixed system directories,
        # never the nix store, so point it at DrumGizmo's LV2 bundle.
        LV2_PATH = "${pkgs.drumgizmo}/lib/lv2";

        # DrumGizmo has no kit-search env var, so this is just a stable path
        # to load once in the plugin (Kit tab -> Drumkit file). The choice is
        # then saved in the project, not here.
        DRUMGIZMO_KIT = "${drumgizmoKit}/DRSKit.xml";

        # Launch REAPER when entering an interactive shell.
        # REAPER only scans its own `lv2path_linux` setting and the standard
        # LV2 directories, never $LV2_PATH from the environment, so link the
        # bundle into ~/.lv2 where it looks unconditionally.
        shellHook = ''
          mkdir -p "$HOME/.lv2"
          ln -sfn ${pkgs.drumgizmo}/lib/lv2/drumgizmo.lv2 "$HOME/.lv2/drumgizmo.lv2"

          case "$-" in
            *i*)
              echo "DrumGizmo kit: $DRUMGIZMO_KIT"
              if [ -z "''${REAPER_NO_AUTOSTART:-}" ]; then
                # REAPER's default startup restores the last project from
                # ~/.config/REAPER/reaper.ini, ignoring the cwd. Always open
                # whatever project lives in this folder instead.
                shopt -s nullglob
                projects=(*.RPP *.rpp)
                if [ ''${#projects[@]} -gt 0 ]; then
                  reaper "''${projects[0]}"
                else
                  reaper -new
                fi
              fi
              ;;
          esac
        '';
      };
    };
}
