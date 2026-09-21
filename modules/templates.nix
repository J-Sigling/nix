{
  # Registers the project templates so they can be used with:
  #   nix flake init -t github:j-sigling/nix#rust
  #   nix flake init -t github:j-sigling/nix#python
  #   nix flake init -t github:j-sigling/nix#blender
  #   nix flake init -t github:j-sigling/nix#dioxus
  #
  # Each template is a self-contained flake under ../templates. It consumes the
  # builders published by modules/lib.nix through the `nix-lib` input, so a
  # generated project never depends on this repository's internal structure.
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
  };
}
