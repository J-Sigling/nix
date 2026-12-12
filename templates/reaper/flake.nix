{
  description = "REAPER song project";

  # Pin nixpkgs so the song keeps the same REAPER version.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          reaper
          git
        ];

        # PipeWire's JACK client must come before REAPER's bundled libjack2.
        LD_LIBRARY_PATH = "${pkgs.pipewire.jack}/lib";

        # Launch REAPER when entering an interactive shell.
        shellHook = ''
          case "$-" in
            *i*)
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
