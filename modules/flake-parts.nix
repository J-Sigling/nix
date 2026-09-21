{
  # This file is the "top-level configuration" bootstrap for flake-parts.
  # It declares which systems we care about and enables the class-keyed module
  # registry (flake.modules.nixos.<name> / flake.modules.homeManager.<name>).
  #
  # Why `inputs` here? flake-parts injects the flake inputs into every module,
  # so we do not need to thread them through manually.
  inputs,
  ...
}:
{
  # `flakeModules.modules` enables `flake.modules.<class>.<name>`.
  # Upstream docs: https://flake.parts/options/flake-parts-modules.html
  imports = [ inputs.flake-parts.flakeModules.modules ];

  # These four match flake-utils' `eachDefaultSystem`, which the old flake used.
  # Keeping them identical means the published `lib` and dev shells stay
  # available on exactly the same systems as before.
  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "x86_64-darwin"
    "aarch64-darwin"
  ];

  # `perSystem` is a function-of-system: anything defined here is produced for
  # every system in `systems` and exposed as e.g. devShells.<system>.<name>.
  perSystem = { pkgs, system, ... }: {
    # Provide a nixpkgs instance to per-system modules (dev shells, packages).
    # This mirrors `nixpkgs.config.allowUnfree = true` from the NixOS side.
    _module.args.pkgs = import inputs.nixpkgs {
      inherit system;
      config.allowUnfree = true;
    };

    # Used by `nix fmt`.
    formatter = pkgs.nixfmt-rfc-style;
  };
}
