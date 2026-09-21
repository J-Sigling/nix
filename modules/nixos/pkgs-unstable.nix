{
  # Supplies an unstable nixpkgs instance to the whole NixOS evaluation as the
  # module argument `pkgsUnstable`. Previously this was threaded through
  # `specialArgs` in flake.nix; expressing it as a module removes that
  # out-of-band channel and keeps the dependency visible in the module graph.
  #
  # The resulting package set is identical to the old
  #   import nixpkgs-unstable { system = "x86_64-linux"; }
  inputs,
  ...
}:
{
  flake.modules.nixos.pkgs-unstable = { pkgs, ... }: {
    _module.args.pkgsUnstable = import inputs.nixpkgs-unstable {
      inherit (pkgs.stdenv.hostPlatform) system;
    };
  };
}
