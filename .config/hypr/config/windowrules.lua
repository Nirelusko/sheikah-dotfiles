-- Window rules wiki https://wiki.hypr.land/Configuring/Basics/Window-Rules/

-- Generic floating position
hl.window_rule({ match = { float = true, class = "negative:^steam.*$" }, center = true, persistent_size = true })

-- Picture-in-Picture
hl.window_rule({
    match             = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$" },
    float             = true,
    keep_aspect_ratio = true,
    size              = { "max(monitor_w, monitor_h)*0.25", "min(monitor_w, monitor_h)*0.25" },
    pin               = true,
})

-- Gaming
local gamingApps = "^(steam_app.*|gamescope)$"
local gamingWorkspace = "name:Gaming"

-- ViceHook (Kerosene's overlay) is a separate Wine window that shares the
-- steam_app class with the game. Letting Hyprland focus/fullscreen it makes it
-- fight the game for focus; ViceHook then hides the menu ("no window in front").
hl.window_rule({
    name             = "vicehook-overlay-no-focus",
    match            = { class = "^(steam_app.*)$", title = "^(ViceHook)$" },
    float            = true,
    no_focus         = true,
    no_initial_focus = true,
    decorate         = false,
    fullscreen_state = 0,
    no_blur          = true,
    suppress_event   = "fullscreen maximize activate activatefocus fullscreenoutput",
})

-- Failsafe for ViceHook: if the overlay still causes LarpCity to leave
-- fullscreen when it maps, put the game back immediately. This fires only
-- when the ViceHook overlay itself opens.
hl.on("window.open", function(w)
    if w == nil or w.title ~= "ViceHook" then
        return
    end
    for _, win in ipairs(hl.get_windows({ class = "steam_app_default" })) do
        if win.initial_title == "Americas" and win.fullscreen ~= 2 then
            hl.dispatch(hl.dsp.window.fullscreen_state({
                internal = 2,
                client = 2,
                action = "set",
                window = win,
            }))
        end
    end
end)

hl.window_rule({ match = { content = "game" }, workspace = gamingWorkspace })
hl.window_rule({ match = { xdg_tag = "^(.*game.*)$" }, workspace = gamingWorkspace })
hl.window_rule({ match = { class = gamingApps }, workspace = gamingWorkspace })
hl.window_rule({ match = { class = "^(steam)$", title = "^(Friends List)$" }, float = true })
hl.window_rule({ match = { class = "^(steam)$", title = "^(Launching\\.{3})$" }, float = true, center = true, workspace = gamingWorkspace })
hl.window_rule({
    match = {
        class         = "^(gamescope)$",
        title         = "^(.+)$",
        initial_title = "negative:^(.*\\\\home\\\\.*)$",
    },
    content          = "game",
    decorate         = false,
    fullscreen_state = 2,
    size             = { "monitor_w", "monitor_h" },
})
hl.window_rule({
    match = {
        class = "^(steam_app.*)$",
        title = "^(Americas.*)$",
    },
    workspace        = gamingWorkspace,
    decorate         = false,
    fullscreen_state = 2,
    opacity          = "1.0 override",
    no_blur          = true,
})

-- Apps
hl.window_rule({ match = { class = "^(.*\\.exe)$", float = true }, monitor = PRIMARY_MONITOR, center = true, fullscreen_state = 0 })
hl.window_rule({ match = { class = "^(.*[Ll]auncher.*)$" }, float = true, monitor = PRIMARY_MONITOR })
hl.window_rule({ match = { class = "^(.*[Cc]alc.*)$" }, float = true, size = { "max(monitor_w, monitor_h)*0.17", "min(monitor_w, monitor_h)*0.43" } })
hl.window_rule({ match = { class = "^(org\\.kde\\.keditfiletype)$" }, float = true })
hl.window_rule({ match = { class = "^(org\\.kde\\.ark)$" }, size = { "max(monitor_w, monitor_h)*0.40", "min(monitor_w, monitor_h)*0.40" } })
hl.window_rule({ match = { class = "^(.*satty.*)$", title = "^(Satty)$" }, min_size = { "max(monitor_w, monitor_h)*0.35", "min(monitor_w, monitor_h)*0.35" }, float = true })

-- kitty transparency (background_opacity in kitty.conf) gets frosted by the
-- global decoration.blur settings in decorations.lua — no per-window rule
-- needed (the lua API only has no_blur opt-out, no positive blur field).

-- kitty gets the bronze slate border instead of the persona green one.
-- active only, inactive falls back to the grey in decorations.lua
hl.window_rule({
    name         = "kitty-slate-border",
    match        = { class = "^(kitty)$" },
    border_color = { colors = { "rgba(C89D54ff)", "rgba(8C6D3Fff)" }, angle = 45 },
})

-- Opacity is handled globally in decorations.lua:
-- focused windows are solid, unfocused windows are transparent.

-- Float Utility Windows
local floatApps = {
    { class = "^(kvantummanager|qt[56]ct|nwg-look)$" },
    { class = "^(org.pulseaudio.pavucontrol|blueman-manager|nm-applet|nm-connection-editor)$" },
    { title = "^(Winetricks.*|Protontricks.*)$" },
}
for _, m in ipairs(floatApps) do hl.window_rule({ match = m, float = true }) end

-- Float Common Modals
local modalMatches = {
    { title = "^(Open|Authentication Required|Add Folder to Workspace|Choose Files|Save As|Confirm to replace files|File Operation Progress)$" },
    { initial_title = "^(Open File)$" },
    { class = "^([Xx]dg-desktop-portal-gtk)$" },
    { title = "^(File Upload|Choose wallpaper|Library)(.*)$" },
    { class = "^(.*dialog.*)$" },
    { title = "^(.*dialog.*)$" },
    { class = "^(hyprland-share-picker)$"},
}
for _, m in ipairs(modalMatches) do hl.window_rule({ match = m, float = true }) end

-- Ignore maximize requests from all apps
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Fix some dragging issues with XWayland
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})
