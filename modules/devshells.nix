{
  # The repository's own development shell, available as
  #   nix develop          (default)
  #   nix develop .#default
  #
  # It reuses the public builder published by modules/lib.nix instead of
  # duplicating the logic. `config.flake.lib.rust.<system>` is that output.
  config,
  ...
}:
{
  perSystem = { system, ... }: {
    devShells.default = config.flake.lib.rust.${system}.mkRustShell { };
  };
}
