{
  # Hyprland configuration. Old home/siglaz/hyprland.nix.
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
      wofi # Wayland app launcher
    ];

    services.hyprpaper = {
      enable = true;
      settings = {
        preload = [ "~/Pictures/nixoswallpaper.png" ];
        wallpaper = [ "eDP-1,~/Pictures/nixoswallpaper.png" ];
      };
    };

    wayland.windowManager.hyprland = {
      enable = true;
      settings = {
        # Monitor configuration
        monitor = [
          "DP-4,3440x1440@174.96,auto,1" # MEG 342C OLED at max refresh
        ];

        # Input configuration
        input = {
          kb_layout = "us,se";
          kb_variant = "";
          kb_model = "";
          kb_options = "grp:alt_space_toggle";
          kb_rules = "";
        };

        # XWayland settings
        xwayland = {
          force_zero_scaling = true;
        };

        # Autostart
        exec-once = [
          "nm-applet --indicator"
          "blueman-applet"
        ];

        # Always open these apps on workspace 1
        windowrulev2 = map (app: "workspace 1 silent, initialTitle:(${app})") [
          "scrooge"
        ];

        # Variables
        "$mainMod" = "SUPER";
        "$terminal" = "kitty";
        "$browser" = "brave";
        "$launcher" = "wofi --show drun";

        # Keybindings
        bind = [
          # Application shortcuts
          "$mainMod, K, exec, $terminal"
          "$mainMod, B, exec, $browser"
          "$mainMod, S, exec, spotify"
          "$mainMod, D, exec, $launcher"
          "$mainMod, U, exec, blueman-manager"

          # Window actions
          "$mainMod, C, killactive"
          "$mainMod, E, exit"
          "$mainMod, O, exec, hyprctl dispatch exit"
          "$mainMod, Q, togglefloating"
          "$mainMod, F, fullscreen, 0"
          "$mainMod, P, pseudo"
          "$mainMod, J, togglesplit"

          # Cycle through windows (SUPER + up/down)
          "$mainMod, up, cyclenext"
          "$mainMod, down, cyclenext, prev"

          # Move windows (arrow keys)
          "$mainMod SHIFT, left, movewindow, l"
          "$mainMod SHIFT, right, movewindow, r"
          "$mainMod SHIFT, up, movewindow, u"
          "$mainMod SHIFT, down, movewindow, d"

          # Enter workspace view mode (mainMod + V)
          "$mainMod, V, submap, view_workspace"

          # Enter workspace move mode (mainMod + M)
          "$mainMod, M, submap, move_workspace"

          # Special workspace (scratchpad)
          "$mainMod SHIFT, S, movetoworkspace, special:magic"

          # Scroll through workspaces
          "$mainMod, right, workspace, e+1"
          "$mainMod, left, workspace, e-1"

          # Cycle through windows
          "$mainMod, TAB, cyclenext"
          "$mainMod SHIFT, TAB, cyclenext, prev"
        ];

        # Media key bindings (bindl = binds that work even when locked)
        bindl = [
          ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
          ", XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
          ", XF86AudioRaiseVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"
          ", XF86AudioMicMute, exec, wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
          ", XF86MonBrightnessDown, exec, brightnessctl set 5%-"
          ", XF86MonBrightnessUp, exec, brightnessctl set 5%+"
        ];

        # Mouse bindings
        bindm = [
          "$mainMod, mouse:272, movewindow" # Left click drag to move
          "$mainMod, mouse:273, resizewindow" # Right click drag to resize
        ];

        # Resize windows with SUPER + CTRL + arrow keys
        binde = [
          "$mainMod CTRL, right, resizeactive, 30 0"
          "$mainMod CTRL, left, resizeactive, -30 0"
          "$mainMod CTRL, up, resizeactive, 0 -30"
          "$mainMod CTRL, down, resizeactive, 0 30"
        ];

        # General settings
        general = {
          gaps_in = 5;
          gaps_out = 10;
          border_size = 2;
          "col.active_border" = "rgba(33ccffee) rgba(00ff99ee) 45deg";
          "col.inactive_border" = "rgba(595959aa)";
          layout = "dwindle";
        };

        # Decoration
        decoration = {
          rounding = 8;
          blur = {
            enabled = true;
            size = 3;
            passes = 1;
          };
        };

        # Animations
        animations = {
          enabled = true;
          bezier = [
            "myBezier, 0.05, 0.9, 0.1, 1.05"
          ];
          animation = [
            "windows, 1, 7, myBezier"
            "windowsOut, 1, 7, default, popin 80%"
            "border, 1, 10, default"
            "borderangle, 1, 8, default"
            "fade, 1, 7, default"
            "workspaces, 1, 6, default"
          ];
        };

        # Layout settings
        dwindle = {
          pseudotile = true;
          preserve_split = true;
        };

        # Misc settings
        misc = {
          force_default_wallpaper = 0;
          disable_hyprland_logo = true;
        };
      };

      # Submap configurations (must use extraConfig)
      extraConfig = ''
        # Submap for viewing workspaces (SUPER + V, then number)
        submap = view_workspace
        bind = , 1, workspace, 1
        bind = , 1, submap, reset
        bind = , 2, workspace, 2
        bind = , 2, submap, reset
        bind = , 3, workspace, 3
        bind = , 3, submap, reset
        bind = , 4, workspace, 4
        bind = , 4, submap, reset
        bind = , 5, workspace, 5
        bind = , 5, submap, reset
        bind = , 6, workspace, 6
        bind = , 6, submap, reset
        bind = , 7, workspace, 7
        bind = , 7, submap, reset
        bind = , 8, workspace, 8
        bind = , 8, submap, reset
        bind = , 9, workspace, 9
        bind = , 9, submap, reset
        bind = , 0, workspace, 10
        bind = , 0, submap, reset
        bind = , KP_End, workspace, 1
        bind = , KP_End, submap, reset
        bind = , KP_Down, workspace, 2
        bind = , KP_Down, submap, reset
        bind = , KP_Next, workspace, 3
        bind = , KP_Next, submap, reset
        bind = , KP_Left, workspace, 4
        bind = , KP_Left, submap, reset
        bind = , KP_Begin, workspace, 5
        bind = , KP_Begin, submap, reset
        bind = , KP_Right, workspace, 6
        bind = , KP_Right, submap, reset
        bind = , KP_Home, workspace, 7
        bind = , KP_Home, submap, reset
        bind = , KP_Up, workspace, 8
        bind = , KP_Up, submap, reset
        bind = , KP_Prior, workspace, 9
        bind = , KP_Prior, submap, reset
        bind = , KP_Insert, workspace, 10
        bind = , KP_Insert, submap, reset
        bind = , escape, submap, reset
        submap = reset

        # Submap for moving windows to workspaces (SUPER + M, then number)
        submap = move_workspace
        bind = , 1, movetoworkspace, 1
        bind = , 1, submap, reset
        bind = , 2, movetoworkspace, 2
        bind = , 2, submap, reset
        bind = , 3, movetoworkspace, 3
        bind = , 3, submap, reset
        bind = , 4, movetoworkspace, 4
        bind = , 4, submap, reset
        bind = , 5, movetoworkspace, 5
        bind = , 5, submap, reset
        bind = , 6, movetoworkspace, 6
        bind = , 6, submap, reset
        bind = , 7, movetoworkspace, 7
        bind = , 7, submap, reset
        bind = , 8, movetoworkspace, 8
        bind = , 8, submap, reset
        bind = , 9, movetoworkspace, 9
        bind = , 9, submap, reset
        bind = , 0, movetoworkspace, 10
        bind = , 0, submap, reset
        bind = , KP_End, movetoworkspace, 1
        bind = , KP_End, submap, reset
        bind = , KP_Down, movetoworkspace, 2
        bind = , KP_Down, submap, reset
        bind = , KP_Next, movetoworkspace, 3
        bind = , KP_Next, submap, reset
        bind = , KP_Left, movetoworkspace, 4
        bind = , KP_Left, submap, reset
        bind = , KP_Begin, movetoworkspace, 5
        bind = , KP_Begin, submap, reset
        bind = , KP_Right, movetoworkspace, 6
        bind = , KP_Right, submap, reset
        bind = , KP_Home, movetoworkspace, 7
        bind = , KP_Home, submap, reset
        bind = , KP_Up, movetoworkspace, 8
        bind = , KP_Up, submap, reset
        bind = , KP_Prior, movetoworkspace, 9
        bind = , KP_Prior, submap, reset
        bind = , KP_Insert, movetoworkspace, 10
        bind = , KP_Insert, submap, reset
        bind = , escape, submap, reset
        submap = reset
      '';
  };
}
