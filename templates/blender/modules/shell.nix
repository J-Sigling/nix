{
  # The development shell. `inputs.nix-lib.lib.blender.<system>` is the builder
  # published by the parent repository.
  inputs,
  ...
}:
{
  perSystem = { system, pkgs, ... }: {
    devShells.default = inputs.nix-lib.lib.blender.${system}.mkBlenderShell {
      # Add your project-specific customizations here
      extraEnv = {
        # Add environment variables here
        # BLENDER_USER_SCRIPTS = "./scripts";
      };
      extraNativeBuildInputs = with pkgs; [
        # Add build-time tools here
      ];
      extraBuildInputs = with pkgs; [
        # Add runtime dependencies here
        # python3
      ];
      extraShellHook = ''
        # Add extra shell hook commands here
      '';
    };
  };
}
