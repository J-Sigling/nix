{
  # Registers the project templates so they can be used with:
  #   nix flake init -t github:j-sigling/nix#rust
  #   nix flake init -t github:j-sigling/nix#python
  #   nix flake init -t github:j-sigling/nix#blender
  #   nix flake init -t github:j-sigling/nix#dioxus
  #   nix flake init -t github:j-sigling/nix#reaper
  #
  # The rust/python/blender templates are self-contained dendritic flakes under
  # ../templates. They consume the builders published by modules/lib.nix
  # through the `nix-lib` input, so a generated project never depends on this
  # repository's internal structure. The reaper template is a plain song-repo
  # skeleton that pins its own nixpkgs instead.
  ...
}:
{
  flake.templates = {
    rust = {
      path = ../templates/rust;
      description = "Rust project template using the rust library";
    };
    blender = {
      path = ../templates/blender;
      description = "Blender development environment";
    };
    python = {
      path = ../templates/python;
      description = "Python project template with uv and ruff";
    };
    dioxus = {
      path = ../templates/skills/dioxus;
      description = "Dioxus 0.7 OpenCode skill";
    };
    reaper = {
      path = ../templates/reaper;
      description = "REAPER song project (Git-friendly, media ignored)";
    };
  };
}
