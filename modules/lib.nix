{
  # Publishes the reusable dev-environment builders as a PUBLIC flake output:
  #
  #   outputs.lib.rust.<system>.mkRustShell
  #   outputs.lib.python.<system>.mkPythonShell
  #   outputs.lib.blender.<system>.mkBlenderShell
  #
  # External projects (the templates in ../templates) consume these through the
  # `nix-lib` input, e.g. `nix-lib.lib.rust.${system}.mkRustShell`.
  #
  # Note: flake-utils' `eachDefaultSystem` transposes the attribute set it is
  # given: `eachDefaultSystem (system: { rust = ...; })` becomes
  # `{ rust.<system> = ...; }`. Keeping all languages in one call is therefore
  # what produces the `lib.<language>.<system>` shape.
  #
  # The actual implementations live in modules/_lib/ and are intentionally NOT
  # imported as flake-parts modules (the "_" prefix tells import-tree to skip
  # them). They are plain functions, not configuration modules.
  inputs,
  ...
}:
{
  flake.lib = inputs.flake-utils.lib.eachDefaultSystem (system: {
    rust = import ./_lib/rust.nix {
      inherit (inputs) nixpkgs flake-utils rust-overlay;
      nixpkgsUnstable = inputs.nixpkgs-unstable;
    } system;

    python = import ./_lib/python.nix {
      inherit (inputs) nixpkgs flake-utils;
    } system;

    blender = import ./_lib/blender.nix {
      inherit (inputs) nixpkgs flake-utils;
    } system;
  });
}
