{
  # Noctalia desktop shell (bar, launcher, notifications, control center,
  # lock screen, OSD, wallpaper, ...). Replaces waybar/wofi/hyprpaper.
  #
  # As of NixOS 26.11 / home-manager release-26.11, home-manager ships its own
  # `programs.noctalia` module, so we use that instead of importing the
  # `noctalia` flake's home module. Importing both defines the same options
  # twice and breaks evaluation. The flake input is kept pinned in flake.nix
  # (and its Cachix substituter in modules/nixos/common.nix) but is no longer
  # imported here.
  #
  # `settings` is intentionally empty for now, so Noctalia saves GUI changes to
  # ~/.local/state/noctalia/settings.toml while you dial things in. Once happy,
  # export them and switch to a file (see docs/NoctaliaInstruction.md):
  #
  #   settings = ./noctalia/config.toml;
  ...
}:
{
  programs.noctalia = {
    enable = true;
    settings = { };
  };
}
