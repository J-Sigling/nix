{
  description = "Rust development environment with RustRover";

  # A standalone dendritic flake: like the parent repository but minimal.
  # Every *.nix under ./modules is auto-imported by import-tree.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    # The builder functions live in this repository's `lib` output.
    # Update the owner/repo to your own fork if you renamed it.
    nix-lib.url = "github:j-sigling/nix";
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ (inputs.import-tree ./modules) ];
    };
}
