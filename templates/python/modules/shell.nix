{
  # The development shell. `inputs.nix-lib.lib.python.<system>` is the builder
  # published by the parent repository.
  inputs,
  ...
}:
{
  perSystem = { system, pkgs, ... }: {
    devShells.default = inputs.nix-lib.lib.python.${system}.mkPythonShell {
      # Add your project-specific customizations here
      # pythonVersion = pkgs.python313;  # Override Python version (default: python314)
      extraEnv = {
        # Add environment variables here
        # EXAMPLE_VAR = "value";
      };
      extraNativeBuildInputs = with pkgs; [
        # Add build-time tools here
        # gcc
      ];
      extraBuildInputs = with pkgs; [
        # Add runtime dependencies here
        # postgresql
      ];
      extraShellHook = ''
        # Add extra shell hook commands here
        # uv venv --python ${pkgs.python314}/bin/python
      '';
    };
  };
}
