{
  ...
  # Hyprland configuration.
  #
  # The configuration itself lives in ./hyprland.lua, a plain Lua file, because
  # Hyprland 0.57+ only reads the Lua dialect (hyprlang was removed). Keeping it
  # as real Lua gives syntax highlighting and lets it be edited without
  # translating everything into Nix attrsets.
  #
  # Home Manager still owns the final file: `extraConfig` is appended to the
  # generated ~/.config/hypr/hyprland.lua, and `configType = "lua"` selects the
  # Lua renderer.
  #
  # Wallpaper and the shell (bar/launcher/notifications) are handled by
  # Noctalia (see modules/_home/noctalia.nix).
}:
{
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    extraConfig = builtins.readFile ./hyprland.lua;
  };
}
