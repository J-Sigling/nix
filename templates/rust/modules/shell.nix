{
  # The development shell. `inputs.nix-lib.lib.rust.<system>` is the builder
  # published by the parent repository.
  inputs,
  ...
}:
{
  perSystem = { system, pkgs, ... }: {
    devShells.default = inputs.nix-lib.lib.rust.${system}.mkRustShell {
      # ide = "pycharm";  # Choose IDE: "rustrover" (default), "pycharm", "air", "zeditor"
      # enableSccache = false;
      # sccacheCacheSize = "30G";
      # sccacheIdleTimeout = 0;
      # sccacheBaseDirs = [ "$HOME/RustroverProjects" "$HOME/.air/worktrees" ];
      extraEnv = {
        # Add environment variables here
        # EXAMPLE_VAR = "value";
      };
      extraNativeBuildInputs = with pkgs; [
        # Add build-time tools here
        # cmake
      ];
      extraBuildInputs = with pkgs; [
        # Add runtime dependencies here
        # postgresql
      ];
      extraShellHook = ''
        # Add extra shell hook commands here
      '';
    };
  };
}
