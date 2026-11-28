{
  description = "REAPER song project";

  # A song repo is not a code project, so this template is deliberately a plain
  # flake instead of the dendritic flake-parts/import-tree setup used by the
  # rust/python/blender templates.
  #
  # The pinned nixpkgs is what makes the session reproducible: `nix develop`
  # gives you the REAPER version the song was last mixed with. The Windows
  # plugin runtime (yabridge + Wine + the ~/.wine-neuraldsp prefix) stays
  # machine-wide in the main NixOS configuration; do not duplicate it here.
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

        # REAPER's RPATH points at libjack2, which expects a real jackd. Put
        # PipeWire's JACK client first so REAPER can create a JACK client.
        # This is declarative on purpose: no environment setup in the hook.
        LD_LIBRARY_PATH = "${pkgs.pipewire.jack}/lib";

        # Launch REAPER when entering the shell. The hook sets no variables;
        # `nix develop -c ...` is left alone because it is not interactive.
        shellHook = ''
          case "$-" in
            *i*)
              if [ -z "''${REAPER_NO_AUTOSTART:-}" ]; then
                reaper
              fi
              ;;
          esac
        '';
      };
    };
}
