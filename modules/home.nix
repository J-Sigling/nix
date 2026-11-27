{
  # Home Manager feature modules live as *plain* Home Manager modules in
  # modules/_home/ (the leading underscore makes import-tree skip them).
  #
  # This file publishes them into flake-parts' class-keyed registry so they are
  # addressable by name as `self.modules.homeManager.<name>` for reuse.
  #
  # Why keep the implementations as plain modules instead of writing
  # `flake.modules.homeManager.<name> = ...` in each file? Because Home Manager
  # merges list options such as `home.packages` in module order, and the
  # registry wraps modules as deferred modules, which shifts that order. The
  # plain modules are imported by path from modules/nixos/home.nix so the
  # resulting build is byte-for-byte identical to the pre-dendritic layout.
  ...
}:
{
  flake.modules.homeManager = {
    common = import ./_home/common.nix;
    packages = import ./_home/packages.nix;
    hyprland = import ./_home/hyprland.nix;
    noctalia = import ./_home/noctalia.nix;
    music = import ./_home/music.nix;
  };
}
