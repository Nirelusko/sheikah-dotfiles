local mainMod = "SUPER"
local launchPrefix = "uwsm app -- " -- if you are not using UWSM, make this empty (e.g. "")

-- Window management

-- Window manipulation
hl.bind(mainMod .. " + Escape",   hl.dsp.exec_cmd("hyprctl kill"))
hl.bind(mainMod .. " + Q",        hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + J",        hl.dsp.layout("togglesplit"))

-- Move active window across monitors (mouse)
hl.bind(mainMod .. " + SHIFT + mouse_up",   hl.dsp.window.move({ monitor = "-1" }))
hl.bind(mainMod .. " + SHIFT + mouse_down", hl.dsp.window.move({ monitor = "+1" }))

-- Move & Resize with mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag())
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize())

-- Move cursor to the next monitor
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ monitor = "+1" }))



-- Launcher

hl.bind(mainMod .. " + Return",     hl.dsp.exec_cmd(launchPrefix .. TERMINAL))
hl.bind(mainMod .. " + E",          hl.dsp.exec_cmd(launchPrefix .. FILE_MANAGER))
hl.bind(mainMod .. " + T",          hl.dsp.exec_cmd(launchPrefix .. EDITOR))
hl.bind(mainMod .. " + C",          hl.dsp.exec_cmd(launchPrefix .. CALCULATOR))
hl.bind(mainMod .. " + F",          hl.dsp.exec_cmd(launchPrefix .. BROWSER))
hl.bind(mainMod .. " + M",          hl.dsp.exec_cmd(launchPrefix .. MUSIC))
hl.bind("XF86Calculator",           hl.dsp.exec_cmd(launchPrefix .. CALCULATOR))
hl.bind(mainMod .. " + W",          hl.dsp.exec_cmd(launchPrefix .. DISCORD))
hl.bind("CONTROL + SHIFT + Escape", hl.dsp.exec_cmd(launchPrefix .. TERMINAL .. " -e btop"))

-- Quickshell global shortcuts (names come from ~/.config/quickshell/shell.qml)
hl.bind(mainMod .. " + D", hl.dsp.global("quickshell:launcher"),  { description = "Quickshell: toggle app launcher" })
hl.bind(mainMod .. " + X", hl.dsp.global("quickshell:dashboard"), { description = "Quickshell: toggle dashboard" })
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))

-- Hardware controls

-- Audio
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+ -l 1.0"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),   { locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })

-- Media
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- Brightness
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set +5%"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })

-- Utilities

-- Screen Capture
hl.bind(mainMod .. " + P",         hl.dsp.exec_cmd("hyprpicker -a -n"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("sh -c 'slurp | grim -g - - | wl-copy'"))
hl.bind(mainMod .. " + Print",     hl.dsp.exec_cmd("sh -c 'grim - | wl-copy'"))

-- Theming and Wallpaper
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("~/.config/hypr/scripts/wallpaper.sh"))

-- Workspaces & monitors

-- Workspaces: odd on monitor 1 (DP-1) | even on monitor 2 (DP-2)

-- Switch / move to a specific workspace (standard Hyprland behavior)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))      -- SUPER+1..9,0 switch
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i })) -- SUPER+SHIFT+1..9,0 move window
end

-- Gaming workspace
hl.bind(mainMod .. " + G",         hl.dsp.focus({ workspace = "name:Gaming" }))       -- SUPER+G enter gaming
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.window.move({ workspace = "name:Gaming" }))  -- SUPER+SHIFT+G move window to gaming

-- GTA VI (LarpCity): SUPER+F4 sends Insert to the game, which ViceHook uses
-- as its plugin-reload key (no physical Insert key needed). One press after
-- editing mods/Kerosene/settings.ini makes Kerosene pick up menu_key=F1 and
-- ghost_key=F3. Plain F4/F3 pass through to the game untouched:
--   F4 = VISE trainer menu, F3 = Kerosene Ghost Observer, F1 = Kerosene menu.
local function larpGameActive()
    local w = hl.get_active_window()
    return w ~= nil
        and w.initial_title ~= nil
        and w.initial_title:sub(1, 8) == "Americas"
end

hl.bind(mainMod .. " + F4", function()
    if larpGameActive() then
        hl.dispatch(hl.dsp.send_shortcut({ mods = "", key = "Insert", window = "activewindow" }))
    else
        hl.dispatch(hl.dsp.send_shortcut({ mods = mainMod, key = "F4", window = "activewindow" }))
    end
end, { description = "Game: reload ViceHook plugins" })

-- F4/F3 are intentionally unbound: they reach the game natively (F4 = VISE
-- trainer menu, F3 = Kerosene Ghost Observer per settings.ini ghost_key=F3).
