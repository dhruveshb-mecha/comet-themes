-- Comet "Arc Reactor" theme for Hyprland (loaded from hyprland.lua via require("comet"))
-- Palette: hot-rod red #c8102e, gold #f2b705, arc cyan #5ce1ff, gunmetal #0b0d12

local HOME = os.getenv("HOME")
local BIN  = HOME .. "/.config/hypr/bin/"

hl.monitor({ output = "DSI-1", mode = "preferred", position = "auto", scale = 1.333333 })

hl.config({
    general = {
        gaps_in = 6,
        gaps_out = 10,
        border_size = 3,
        col = {
            active_border   = { colors = { "rgba(f2b705ff)", "rgba(c8102eff)", "rgba(5ce1ffff)" }, angle = 45 },
            inactive_border = "rgba(5a1018aa)",
        },
        resize_on_border = true,
        layout = "dwindle",
    },
    decoration = {
        rounding = 14,
        rounding_power = 2,
        active_opacity = 1.0,
        inactive_opacity = 0.92,
        shadow = { enabled = true, range = 14, render_power = 2, color = 0x66c8102e },
        blur = { enabled = false },   -- too heavy for the GC7000
    },
    debug = { disable_logs = true },
    input = { touchdevice = { output = "DSI-1" } },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        background_color = 0x0b0d12,
    },
    gestures = {
        workspace_swipe_touch = true,
        workspace_swipe_cancel_ratio = 0.15,
    },
})

-- Snappier "suit-up" animations
hl.curve("suitUp", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.05} } })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 4,   bezier = "suitUp", style = "popin 70%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2,   bezier = "suitUp", style = "popin 70%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3,   bezier = "suitUp", style = "slide" })
hl.animation({ leaf = "border",     enabled = true, speed = 6,   bezier = "suitUp" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 60, bezier = "linear", style = "loop" })

-- ---------------- touch gestures (hyprgrass) ----------------
local NO_GESTURES = io.open(HOME .. "/.config/hypr/no-hyprgrass", "r")
if NO_GESTURES then NO_GESTURES:close() end
local ok, err = NO_GESTURES and true or nil, nil
if not NO_GESTURES then ok, err = pcall(function()
    hl.plugin.load(HOME .. "/.local/lib/hyprgrass/libhyprgrass.so")
    hl.config({ plugin = { hyprgrass = {
        sensitivity = 4.0,
        long_press_delay = 450,
        edge_margin = 27,
        hold_touches = true,
    } } })
    local g = hl.plugin.hyprgrass
    -- swipe up from the bottom edge: app launcher
    g.bind({ pattern = { kind = "edge", origin = "down", direction = "up" },   action = hl.dsp.exec_cmd(BIN .. "launcher.sh") })
    -- swipe down from the top edge: on-screen keyboard
    g.bind({ pattern = { kind = "edge", origin = "up", direction = "down" },   action = hl.dsp.exec_cmd(BIN .. "osk.sh toggle") })
    -- swipe in from the right edge: close the window
    g.bind({ pattern = { kind = "edge", origin = "right", direction = "left" }, action = hl.dsp.window.close() })
    -- swipe in from the left edge: toggle fullscreen
    g.bind({ pattern = { kind = "edge", origin = "left", direction = "right" }, action = hl.dsp.window.fullscreen() })
    -- 3-finger tap: float / tile ; 2-finger long-press: drag window
    g.bind({ pattern = { kind = "tap", fingers = 3 }, action = hl.dsp.window.float({ action = "toggle" }) })
    g.bind({ pattern = { kind = "longpress", fingers = 2 }, action = hl.dsp.window.drag(), mouse = true })
    -- 3-finger horizontal swipe: switch workspace (live, follows the finger)
    g.gesture({ pattern = { kind = "swipe", fingers = 3, direction = "horizontal" }, action = "workspace" })
end) end
if not ok then
    hl.notification.create({ text = "hyprgrass: " .. tostring(err), timeout = 8000 })
end

-- ---------------- autostart ----------------
hl.on("hyprland.start", function()
    -- register with systemd/dbus so portals and session services start
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start hyprland-session.target")
    hl.exec_cmd("swaybg -m fill -i " .. HOME .. "/.config/hypr/arc-wallpaper.png")
    hl.exec_cmd("waybar")
    hl.exec_cmd(BIN .. "osk.sh start")
end)
