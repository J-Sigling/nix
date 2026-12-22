-- Hyprland configuration.
--
-- This file is imported into the Home Manager module
-- (modules/_home/hyprland.nix) with `builtins.readFile`, and Home Manager
-- writes it out as ~/.config/hypr/hyprland.lua. Hyprland 0.57+ only reads the
-- Lua dialect, so this is the config the compositor executes at login.
--
-- Edit this file, then rebuild/reload. `hyprctl reload` applies changes to a
-- running session; changes are not hot-reloaded automatically.

------------------
---- MONITORS ----
------------------

hl.monitor({
    output   = "DP-4",
    mode     = "3440x1440@174.96", -- MEG 342C OLED at max refresh
    position = "auto",
    scale    = 1,
})


---------------------
---- AUTOSTART ----
---------------------

-- Noctalia is the desktop shell (bar, launcher, notifications, ...).
hl.on("hyprland.start", function()
    hl.exec_cmd("noctalia")
end)


----------------------
---- CONFIGURATION ----
----------------------

hl.config({
    input = {
        kb_layout  = "us,se",
        kb_variant = "",
        kb_model   = "",
        kb_options = "grp:alt_space_toggle",
        kb_rules   = "",
    },

    xwayland = {
        force_zero_scaling = true,
    },

    general = {
        gaps_in     = 5,
        gaps_out    = 10,
        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        layout = "dwindle",
    },

    decoration = {
        rounding = 8,
        blur = {
            enabled = true,
            size    = 3,
            passes  = 1,
        },
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },
})


--------------------
---- ANIMATIONS ----
--------------------

hl.curve("myBezier", {
    type   = "bezier",
    points = { { 0.05, 0.9 }, { 0.1, 1.05 } },
})

hl.animation({ leaf = "windows",     enabled = true, speed = 7,  bezier = "myBezier" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 7,  bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",      enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 8,  bezier = "default" })
hl.animation({ leaf = "fade",        enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 6,  bezier = "default" })


---------------------
---- WINDOW RULES ----
---------------------

-- Noctalia's settings window floats.
hl.window_rule({
    name  = "noctalia-float",
    match = { class = "^(dev.noctalia.Noctalia)$" },
    float = true,
})

hl.window_rule({
    name  = "noctalia-size",
    match = { class = "^(dev.noctalia.Noctalia)$" },
    size  = "1080 920",
})

-- Open these apps silently on workspace 1.
for _, app in ipairs({ "scrooge", "slice-test" }) do
    hl.window_rule({
        name      = app .. "-initial-workspace",
        match     = { initial_title = "^(" .. app .. ")$" },
        workspace = "1 silent",
    })
end


--------------------
---- LAYER RULES ----
--------------------

-- Blur Noctalia's surfaces and let Noctalia animate them itself.
hl.layer_rule({
    name         = "noctalia-layers",
    match        = { namespace = "^(noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher))$" },
    blur         = true,
    ignore_alpha = 0.5,
    no_anim      = true,
})


---------------------
---- KEYBINDINGS ----
---------------------

-- Application shortcuts
hl.bind("SUPER + K", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + B", hl.dsp.exec_cmd("brave"))
hl.bind("SUPER + S", hl.dsp.exec_cmd("spotify"))
hl.bind("SUPER + G", hl.dsp.exec_cmd("steam"))
hl.bind("SUPER + C", hl.dsp.exec_cmd("discord"))
hl.bind("SUPER + D", hl.dsp.exec_cmd("noctalia msg panel-toggle launcher"))
hl.bind("SUPER + Z", hl.dsp.exec_cmd("noctalia msg settings-toggle"))
hl.bind("ALT + TAB", hl.dsp.exec_cmd("noctalia msg window-switcher"))

-- Window actions
hl.bind("SUPER + W", hl.dsp.window.close())
hl.bind("SUPER + E", hl.dsp.exit())
hl.bind("SUPER + O", hl.dsp.exec_cmd("hyprctl dispatch exit"))
hl.bind("SUPER + Q", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + F", hl.dsp.window.fullscreen())
hl.bind("SUPER + P", hl.dsp.window.pseudo())
hl.bind("SUPER + J", hl.dsp.layout("togglesplit"))

-- Cycle through windows
hl.bind("SUPER + up",   hl.dsp.window.cycle_next())
hl.bind("SUPER + down", hl.dsp.window.cycle_next({ next = false }))

-- Move windows
hl.bind("SUPER + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind("SUPER + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind("SUPER + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind("SUPER + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

-- Enter workspace view mode (SUPER + V) / move mode (SUPER + M)
hl.bind("SUPER + V", hl.dsp.submap("view_workspace"))
hl.bind("SUPER + M", hl.dsp.submap("move_workspace"))

-- Special workspace (scratchpad)
hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through workspaces
hl.bind("SUPER + right", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + left",  hl.dsp.focus({ workspace = "e-1" }))

-- Noctalia control center (window switching is ALT+TAB)
hl.bind("SUPER + TAB", hl.dsp.exec_cmd("noctalia msg panel-toggle control-center"))

-- Region screenshot (Noctalia's built-in snipper)
hl.bind("CTRL + SHIFT + S", hl.dsp.exec_cmd("noctalia msg screenshot-region"))

-- Media keys (work even when the screen is locked)
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("noctalia msg volume-mute"),   { locked = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("noctalia msg volume-down"),   { locked = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("noctalia msg volume-up"),     { locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("noctalia msg brightness-down"), { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("noctalia msg brightness-up"),   { locked = true })

-- Mouse bindings
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Resize windows with SUPER + CTRL + arrow keys
hl.bind("SUPER + CTRL + right", hl.dsp.window.resize({ x = 30,  y = 0,   relative = true }))
hl.bind("SUPER + CTRL + left",  hl.dsp.window.resize({ x = -30, y = 0,   relative = true }))
hl.bind("SUPER + CTRL + up",    hl.dsp.window.resize({ x = 0,   y = -30, relative = true }))
hl.bind("SUPER + CTRL + down",  hl.dsp.window.resize({ x = 0,   y = 30,  relative = true }))


------------------
---- SUBMAPS ----
------------------

-- Press SUPER + V, then a number/keypad key.
hl.define_submap("view_workspace", function()
    for i = 1, 10 do
        local key = tostring(i % 10)
        hl.bind(key, hl.dsp.focus({ workspace = i }))
        hl.bind(key, hl.dsp.submap("reset"))
    end

    for key, ws in pairs({
        KP_End    = 1,
        KP_Down   = 2,
        KP_Next   = 3,
        KP_Left   = 4,
        KP_Begin  = 5,
        KP_Right  = 6,
        KP_Home   = 7,
        KP_Up     = 8,
        KP_Prior  = 9,
        KP_Insert = 10,
    }) do
        hl.bind(key, hl.dsp.focus({ workspace = ws }))
        hl.bind(key, hl.dsp.submap("reset"))
    end

    hl.bind("escape", hl.dsp.submap("reset"))
end)

-- Press SUPER + M, then a number/keypad key.
hl.define_submap("move_workspace", function()
    for i = 1, 10 do
        local key = tostring(i % 10)
        hl.bind(key, hl.dsp.window.move({ workspace = i }))
        hl.bind(key, hl.dsp.submap("reset"))
    end

    for key, ws in pairs({
        KP_End    = 1,
        KP_Down   = 2,
        KP_Next   = 3,
        KP_Left   = 4,
        KP_Begin  = 5,
        KP_Right  = 6,
        KP_Home   = 7,
        KP_Up     = 8,
        KP_Prior  = 9,
        KP_Insert = 10,
    }) do
        hl.bind(key, hl.dsp.window.move({ workspace = ws }))
        hl.bind(key, hl.dsp.submap("reset"))
    end

    hl.bind("escape", hl.dsp.submap("reset"))
end)
