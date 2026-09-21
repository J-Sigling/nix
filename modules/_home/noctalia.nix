{
  # Noctalia desktop shell (bar, launcher, notifications, control center,
  # lock screen, OSD, wallpaper, ...). Replaces waybar/wofi/hyprpaper.
  #
  # The Home Manager module comes from the `noctalia` flake input; `inputs` is
  # forwarded to Home Manager by modules/nixos/home.nix.
  #
  # `settings` is intentionally empty for now, so Noctalia saves GUI changes to
  # ~/.local/state/noctalia/settings.toml while you dial things in. Once happy,
  # export them and switch to a file (see docs/NoctaliaInstruction.md):
  #
  #   settings = ./noctalia/config.toml;
  inputs,
  ...
}:
{
  imports = [ inputs.noctalia.homeModules.default ];

  programs.noctalia = {
    enable = true;
    settings = { };
  };
}
