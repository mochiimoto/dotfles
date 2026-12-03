-- =========================================================
-- Mochii // dotfles // Hyprland
-- Hyprland 0.57+ (Lua configuration)
-- Tokyo Night x custom
--
-- Personal settings live in ~/.config/hypr/user.lua
-- =========================================================

local mainMod = "SUPER"

-- Load user overrides defensively so a typo in user.lua does not
-- leave you without a compositor config.
local ok, user = pcall(require, "user")
if not ok or type(user) ~= "table" then
    user = {}
end

local terminal   = user.terminal or "kitty"
local fileManager = user.file_manager or "kitty -e yazi"
local menu       = user.menu or "fuzzel"
local lock       = user.lock or "hyprlock"
local cursor     = user.cursor or {}
local keyboard   = user.keyboard or {}
local touchpad   = user.touchpad or {}

-- =========================================================
-- MONITORS
-- =========================================================
-- An empty user.monitors table means: place every monitor
-- automatically using its preferred mode.
local monitors = user.monitors or {}
if #monitors == 0 then
    hl.monitor({
        output   = "",
        mode     = "preferred",
        position = "auto",
        scale    = "auto",
    })
else
    for _, monitor in ipairs(monitors) do
        if type(monitor) == "table" and monitor.output then
            hl.monitor(monitor)
        end
    end
end

-- =========================================================
-- ENVIRONMENT
-- =========================================================

hl.env("XCURSOR_SIZE", tostring(cursor.size or 24))
hl.env("HYPRCURSOR_SIZE", tostring(cursor.size or 24))
if cursor.theme then
    hl.env("XCURSOR_THEME", cursor.theme)
    hl.env("HYPRCURSOR_THEME", cursor.theme)
end

hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("MOZ_ENABLE_WAYLAND", "1")

-- =========================================================
-- APPEARANCE
-- =========================================================

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 7,
        border_size = 2,
        layout = "dwindle",

        resize_on_border = false,
        allow_tearing = false,

        col = {
            active_border = "rgba(bb9af7ff)",
            inactive_border = "rgba(3b4261ff)",
        },
    },

    decoration = {
        rounding = 1,
        rounding_power = 1,

        active_opacity = 0.85,
        inactive_opacity = 0.90,

        blur = {
            enabled = true,
            size = 4,
            passes = 2,
            new_optimizations = true,
            ignore_opacity = false,
            vibrancy = 0.1696,
        },
    },

    input = {
        kb_layout = keyboard.layout or "us",
        kb_variant = keyboard.variant or "",
        kb_model = "",
        kb_options = keyboard.options or "",
        kb_rules = "",

        follow_mouse = 1,
        sensitivity = 0,

        touchpad = {
            natural_scroll = touchpad.natural_scroll == true,
            tap_to_click = touchpad.tap_to_click ~= false,
        },
    },

    binds = {
        drag_threshold = 10,
    },

    animations = {
        enabled = true,
    },

    misc = {
        on_focus_under_fullscreen = 2,
        force_default_wallpaper = -1,
        disable_hyprland_logo = true,
    },

    cursor = {
        no_hardware_cursors = false,
    },
})

-- =========================================================
-- LAYOUT CONFIGURATION
-- =========================================================

hl.config({
    dwindle = {
        preserve_split = true,
    },
})

hl.config({
    master = {
        new_status = "master",
    },
})

hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

-- =========================================================
-- WINDOW RULES
-- =========================================================

-- Ignore maximize requests
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Prevent Kitty fullscreen on launch
hl.window_rule({
    name = "no-kitty-fullscreen",
    match = { class = "^kitty$" },
    fullscreen_state = "0 0",
})

-- Keep the welcome window tidy
hl.window_rule({
    name = "dotfles-welcome",
    match = { class = "^dotfles-welcome$" },
    float = true,
    size = "920 640",
})

-- Fix XWayland dragging
hl.window_rule({
    name = "fix-xwayland-drags",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

-- =========================================================
-- LAYER RULES
-- =========================================================

-- Fuzzel
hl.layer_rule({
    match = {
        namespace = "launcher",
    },
    blur = true,
    blur_popups = true,
    ignore_alpha = 0.2,
})

-- Waybar
hl.layer_rule({
    match = {
        namespace = "waybar",
    },
    blur = true,
    ignore_alpha = 0.2,
})

-- =========================================================
-- ANIMATION CURVES
-- =========================================================

hl.curve("velocity", {
    type = "bezier",
    points = {
        { 0.16, 1.0 },
        { 0.30, 1.0 },
    },
})

hl.curve("smooth", {
    type = "bezier",
    points = {
        { 0.22, 1 },
        { 0.1, 1.1 },
    },
})

hl.curve("quick", {
    type = "bezier",
    points = {
        { 0.15, 0.85 },
        { 0.25, 1.0 },
    },
})

hl.curve("overshot", {
    type = "bezier",
    points = {
        { 0.05, 0.9 },
        { 0.1, 1.08 },
    },
})

hl.curve("linearish", {
    type = "bezier",
    points = {
        { 0.3, 0.0 },
        { 0.7, 1.0 },
    },
})

-- =========================================================
-- WINDOW ANIMATIONS
-- =========================================================

hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 4,
    bezier = "velocity",
    style = "popin",
})

hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 4,
    bezier = "smooth",
    style = "popin 85%",
})

hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 3,
    bezier = "quick",
    style = "popin 90%",
})

hl.animation({
    leaf = "windowsMove",
    enabled = true,
    speed = 3,
    bezier = "quick",
})

-- =========================================================
-- FADE ANIMATIONS
-- =========================================================

hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 3.5,
    bezier = "velocity",
})

hl.animation({
    leaf = "fadeLayersIn",
    enabled = true,
    speed = 3,
    bezier = "linearish",
})

hl.animation({
    leaf = "fadeLayersOut",
    enabled = true,
    speed = 3,
    bezier = "linearish",
})

-- =========================================================
-- WORKSPACE ANIMATIONS
-- =========================================================

hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 4.5,
    bezier = "velocity",
    style = "slide",
})

hl.animation({
    leaf = "specialWorkspace",
    enabled = true,
    speed = 3,
    bezier = "smooth",
    style = "slidefadevert 5%",
})

-- =========================================================
-- LAYER ANIMATIONS
-- =========================================================

hl.animation({
    leaf = "layers",
    enabled = true,
    speed = 3.5,
    bezier = "velocity",
    style = "fade",
})

hl.animation({
    leaf = "layersIn",
    enabled = true,
    speed = 3,
    bezier = "quick",
    style = "popin 95%",
})

hl.animation({
    leaf = "layersOut",
    enabled = true,
    speed = 3,
    bezier = "quick",
    style = "popin 95%",
})

-- =========================================================
-- GESTURES
-- =========================================================

-- Three-finger horizontal workspace switching
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

-- =========================================================
-- SCREENSHOTS
-- =========================================================

-- Select region and immediately copy to clipboard
hl.bind(
    "SUPER + SHIFT + S",
    hl.dsp.exec_cmd('grim -g "$(slurp -d)" - | wl-copy')
)

-- Full screen to clipboard
hl.bind(
    "PRINT",
    hl.dsp.exec_cmd("grim - | wl-copy")
)

-- =========================================================
-- APPLICATIONS
-- =========================================================

hl.bind(
    mainMod .. " + RETURN",
    hl.dsp.exec_cmd(terminal)
)

hl.bind(
    mainMod .. " + E",
    hl.dsp.exec_cmd(fileManager)
)

hl.bind(
    mainMod .. " + SPACE",
    hl.dsp.exec_cmd(menu)
)

hl.bind(
    mainMod .. " + L",
    hl.dsp.exec_cmd(lock)
)

-- Keybind cheat sheet
hl.bind(
    mainMod .. " + SHIFT + W",
    hl.dsp.exec_cmd("~/.local/bin/dotfles-welcome --launch")
)

-- Dependency / config checker
hl.bind(
    mainMod .. " + SHIFT + D",
    hl.dsp.exec_cmd('kitty --title "dotfles // doctor" -e sh -c \'~/.local/bin/dotfles-doctor; printf "\\nPress Enter to close..."; read -r _\'')
)

-- =========================================================
-- WINDOW CONTROLS
-- =========================================================

hl.bind(
    mainMod .. " + Q",
    hl.dsp.window.close()
)

hl.bind(
    mainMod .. " + V",
    hl.dsp.window.float({ action = "toggle" })
)

hl.bind(
    mainMod .. " + F",
    hl.dsp.window.fullscreen()
)

hl.bind(
    mainMod .. " + P",
    hl.dsp.window.pseudo()
)

hl.bind(
    mainMod .. " + J",
    hl.dsp.layout("togglesplit")
)

-- =========================================================
-- WINDOW FOCUS
-- =========================================================

hl.bind(mainMod .. " + LEFT", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + RIGHT", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + UP", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + DOWN", hl.dsp.focus({ direction = "down" }))

-- Vim-style focus aliases (ALT avoids clashing with SUPER+L lock)
hl.bind(mainMod .. " + ALT + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + ALT + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + ALT + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + ALT + J", hl.dsp.focus({ direction = "down" }))

-- =========================================================
-- MOVE / RESIZE
-- =========================================================

hl.bind(
    mainMod .. " + mouse:272",
    hl.dsp.window.drag(),
    { mouse = true }
)

hl.bind(
    mainMod .. " + mouse:273",
    hl.dsp.window.resize(),
    { mouse = true }
)

-- =========================================================
-- WORKSPACES
-- =========================================================

-- Workspaces 1-10
for i = 1, 10 do
    local key = i % 10

    hl.bind(
        mainMod .. " + " .. key,
        hl.dsp.focus({ workspace = i })
    )

    hl.bind(
        mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = i })
    )
end

-- Workspace scrolling
hl.bind(
    mainMod .. " + mouse_down",
    hl.dsp.focus({ workspace = "e+1" })
)

hl.bind(
    mainMod .. " + mouse_up",
    hl.dsp.focus({ workspace = "e-1" })
)

-- Scratchpad
hl.bind(
    mainMod .. " + S",
    hl.dsp.workspace.toggle_special("magic")
)

-- =========================================================
-- AUDIO / MEDIA
-- =========================================================

hl.bind(
    "ALT + bracketright",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+")
)

hl.bind(
    "ALT + bracketleft",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")
)

hl.bind(
    "ALT + M",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
)

hl.bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86AudioMute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86AudioNext",
    hl.dsp.exec_cmd("playerctl next"),
    { locked = true }
)

hl.bind(
    "XF86AudioPrev",
    hl.dsp.exec_cmd("playerctl previous"),
    { locked = true }
)

hl.bind(
    "XF86AudioPlay",
    hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true }
)

hl.bind(
    "XF86AudioPause",
    hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true }
)

-- Brightness
hl.bind(
    "XF86MonBrightnessUp",
    hl.dsp.exec_cmd("brightnessctl set +5%"),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86MonBrightnessDown",
    hl.dsp.exec_cmd("brightnessctl set 5%-"),
    { locked = true, repeating = true }
)

-- =========================================================
-- USER KEYBINDS
-- =========================================================

for _, bind in ipairs(user.custom_binds or {}) do
    if type(bind) == "table" and bind.mods and bind.key and bind.command then
        hl.bind(bind.mods .. " + " .. bind.key, hl.dsp.exec_cmd(bind.command))
    end
end

-- =========================================================
-- RELOAD CONFIG
-- =========================================================

hl.bind(
    mainMod .. " + SHIFT + R",
    hl.dsp.reload_config()
)

-- =========================================================
-- STARTUP
-- =========================================================

hl.on("hyprland.start", function()
    local autostart = user.autostart or {
        "waybar",
        "mako",
        "~/.local/bin/dotfles-session",
        "~/.local/bin/velocity-wallpaper-cycle",
    }

    for _, command in ipairs(autostart) do
        if command and command ~= "" then
            hl.exec_cmd(command)
        end
    end

    if user.welcome ~= false then
        hl.exec_cmd("~/.local/bin/dotfles-welcome --first-run")
    end
end)
