{
  description = "Personal Nix configurations and flake libraries";

  # ---------------------------------------------------------------------------
  # INPUTS: the external flakes this configuration depends on.
  # flake-parts and import-tree are what make the "dendritic" structure work:
  #   - flake-parts: turns the flake outputs into a module system.
  #   - import-tree: recursively imports every *.nix under ./modules.
  # ---------------------------------------------------------------------------
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-25.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-utils.url = "github:numtide/flake-utils";
    rust-overlay.url = "github:oxalica/rust-overlay";

    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    # Noctalia desktop shell. The `cachix` branch tracks the latest commit that
    # is already built on their binary cache (see the substituter in
    # modules/nixos/common.nix).
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
  };

  # ---------------------------------------------------------------------------
  # OUTPUTS: deliberately tiny. Every real definition lives in ./modules and is
  # pulled in automatically by import-tree, so there is no manual import list.
  # ---------------------------------------------------------------------------
  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ (inputs.import-tree ./modules) ];
    };
}
