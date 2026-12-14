-- ============================================================================
-- QuickOS AI 6.0 (Arch Linux · Hyprland 0.57+ Native Lua Configuration)
-- Neural Obsidian Architecture — 1px Glacier Hairline + Neural Violet AI Glow
-- ============================================================================

-- 1. Monitor
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- 2. Environment variables
hl.env("XCURSOR_THEME", "__QUICKOS_CURSOR_THEME__")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- 3. Neural Obsidian Visuals & Input
hl.config({
    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
    general = {
        layout                  = "dwindle",
        gaps_in                 = 5,
        gaps_out                = 10,
        border_size             = 1,
        resize_on_border        = true,
        extend_border_grab_area = 18,
        hover_icon_on_border    = true,
        allow_tearing           = false,
        col = {
            active_border   = "rgba(9ec0e670) rgba(a78bfa66) 45deg",
            inactive_border = "rgba(ffffff0f)",
        },
    },
    decoration = {
        rounding         = 11,
        rounding_power   = 2.4,
        active_opacity   = 1.0,
        inactive_opacity = 0.96,
        shadow = {
            enabled      = true,
            range        = 24,
            render_power = 3,
            color        = 0x7a05070c,
        },
        blur = {
            enabled  = true,
            size     = 8,
            passes   = 3,
            vibrancy = 0.16,
        },
    },
    animations = {
        enabled = true,
    },
    dwindle = {
        preserve_split = true,
    },
    input = {
        kb_layout    = "fr",
        kb_variant   = "",
        follow_mouse = 1,
        sensitivity  = 0,
        repeat_delay = 280,
        repeat_rate  = 38,
        touchpad = {
            natural_scroll       = true,
            tap_to_click         = true,
            disable_while_typing = true,
        },
    },
    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
    },
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },
})

-- Optional VM cursor override written dynamically by quick-session
local vm_override = (os.getenv("HOME") or "") .. "/.config/hypr/vm-override.lua"
local f = io.open(vm_override, "r")
if f then
    f:close()
    pcall(dofile, vm_override)
end

-- 4. 3-Finger Touchpad Workspace Swipe
hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

-- 5. Damped Spring Physics & Smooth Reveal Animations
hl.curve("easeOutQuint", { type = "bezier", points = { {0.22, 1}, {0.36, 1} } })
hl.curve("quick",        { type = "bezier", points = { {0.15, 0}, {0.1, 1} } })
hl.curve("neuralSpring", { type = "spring", mass = 1, stiffness = 320, damping = 29 })

hl.animation({ leaf = "global",        enabled = true, speed = 7,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 4,   bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 3.8, spring = "neuralSpring" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 3.4, spring = "neuralSpring", style = "popin 92%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.8, bezier = "quick",        style = "popin 94%" })
hl.animation({ leaf = "fade",          enabled = true, speed = 2.8, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.0, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 3.0, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.6, bezier = "quick",        style = "fade" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 3.4, spring = "neuralSpring", style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 3.2, spring = "neuralSpring", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 3.2, spring = "neuralSpring", style = "slide" })

-- 6. Layer & Floating Window Rules
hl.layer_rule({ name = "blur-waybar",    match = { namespace = "waybar" },                     blur = true, ignore_alpha = 0.25 })
hl.layer_rule({ name = "blur-rofi",      match = { namespace = "rofi" },                       blur = true, ignore_alpha = 0.20 })
hl.layer_rule({ name = "blur-swaync-cc", match = { namespace = "swaync-control-center" },      blur = true, ignore_alpha = 0.25 })
hl.layer_rule({ name = "blur-swaync-nt", match = { namespace = "swaync-notification-window" }, blur = true, ignore_alpha = 0.25 })
hl.layer_rule({ name = "blur-wlogout",   match = { namespace = "logout_dialog" },              blur = true })

hl.window_rule({ name = "float-pavucontrol", match = { class = "pavucontrol" },           float = true, center = true, size = "760 520" })
hl.window_rule({ name = "float-blueman",     match = { class = "blueman-manager" },       float = true, center = true, size = "700 480" })
hl.window_rule({ name = "float-nm",          match = { class = "nm-connection-editor" },  float = true, center = true, size = "680 480" })
hl.window_rule({ name = "float-galculator",  match = { class = "galculator" },            float = true, center = true })
hl.window_rule({ name = "float-wdisplays",   match = { class = "wdisplays" },             float = true, center = true, size = "820 520" })
hl.window_rule({ name = "float-nwglook",     match = { class = "nwg-look" },              float = true, center = true, size = "760 540" })
hl.window_rule({ name = "float-settings",    match = { title = "Parametres QuickOS.*" },  float = true, center = true, size = "780 600" })
hl.window_rule({ name = "float-store",       match = { title = "Boutique QuickOS.*" },    float = true, center = true, size = "780 600" })
hl.window_rule({ name = "float-installer",   match = { title = "Installer QuickOS.*" },   float = true, center = true, size = "800 580" })
hl.window_rule({ name = "float-ai-pad",      match = { class = "quick-ai-scratchpad" },   float = true, center = true, size = "1080 680" })

-- 7. Autostart
hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/local/bin/quick-autostart")
end)

-- 8. Keybindings (Pure Hyprland 0.57+ Lua Dispatchers)
local mod = "SUPER"

-- Launcher
hl.bind("SUPER + SUPER_L", hl.dsp.exec_cmd("/usr/local/bin/quick-launcher"), { release = true })
hl.bind("ALT + space",     hl.dsp.exec_cmd("/usr/local/bin/quick-launcher"))
hl.bind(mod .. " + D",     hl.dsp.exec_cmd("/usr/local/bin/quick-launcher"))

-- Core Apps & QuickOS AI Tools
hl.bind(mod .. " + Return",    hl.dsp.exec_cmd("kitty"))
hl.bind(mod .. " + B",         hl.dsp.exec_cmd("firefox"))
hl.bind(mod .. " + E",         hl.dsp.exec_cmd("thunar"))
hl.bind(mod .. " + A",         hl.dsp.exec_cmd("kitty -e /usr/local/bin/quick-ai"))
hl.bind(mod .. " + SHIFT + A", hl.dsp.exec_cmd("/usr/local/bin/quick-ai-scratchpad"))
hl.bind(mod .. " + W",         hl.dsp.exec_cmd("/usr/local/bin/quick-wallpaper"))
hl.bind(mod .. " + SHIFT + W", hl.dsp.exec_cmd("/usr/local/bin/quick-wifi"))
hl.bind(mod .. " + H",         hl.dsp.exec_cmd("/usr/local/bin/quick-cheatsheet"))
hl.bind(mod .. " + G",         hl.dsp.exec_cmd("/usr/local/bin/quick-gamemode toggle"))
hl.bind(mod .. " + I",         hl.dsp.exec_cmd("/usr/local/bin/quick-settings"))
hl.bind(mod .. " + V",         hl.dsp.exec_cmd("/usr/local/bin/quick-clipboard"))
hl.bind(mod .. " + N",         hl.dsp.exec_cmd("/usr/local/bin/quick-nightlight toggle"))
hl.bind(mod .. " + C",         hl.dsp.exec_cmd("galculator"))
hl.bind(mod .. " + P",         hl.dsp.exec_cmd("hyprpicker -a"))
hl.bind(mod .. " + space",     hl.dsp.exec_cmd("swaync-client -t -sw"))
hl.bind(mod .. " + L",         hl.dsp.exec_cmd("hyprlock --grace 2"))
hl.bind(mod .. " + Escape",    hl.dsp.exec_cmd("/usr/local/bin/quick-powermenu"))

-- Screenshots
hl.bind("Print",               hl.dsp.exec_cmd("/usr/local/bin/quick-screenshot full"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd("/usr/local/bin/quick-screenshot area"))

-- Window Management (Native Lua — zero legacy hyprctl dispatch strings!)
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind("ALT + F4",    hl.dsp.window.close())
hl.bind(mod .. " + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + M", hl.dsp.window.fullscreen({ mode = 0 }))
hl.bind(mod .. " + J", hl.dsp.layout("togglesplit"))

-- Focus Navigation
hl.bind(mod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + down",  hl.dsp.focus({ direction = "down" }))
hl.bind("ALT + Tab",       hl.dsp.window.cycle_next())

-- Workspaces 1..9 via hardware keycodes (AZERTY & QWERTY native)
for i = 1, 9 do
    local code = "code:" .. (9 + i)
    hl.bind(mod .. " + " .. code,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. code, hl.dsp.window.move({ workspace = i }))
end

-- Generic scratchpad
hl.bind(mod .. " + S", hl.dsp.workspace.toggle_special("magic"))

-- Mouse bindings
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })
hl.bind("ALT + mouse:272",      hl.dsp.window.drag(),   { mouse = true })
hl.bind("ALT + mouse:273",      hl.dsp.window.resize(), { mouse = true })

-- Hardware Volume, Backlight & Media Keys
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("/usr/local/bin/quick-osd vol-up"),      { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("/usr/local/bin/quick-osd vol-down"),    { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("/usr/local/bin/quick-osd vol-mute"),    { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("/usr/local/bin/quick-osd bright-up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("/usr/local/bin/quick-osd bright-down"), { locked = true, repeating = true })
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"),                       { locked = true })
hl.bind("XF86AudioPause",        hl.dsp.exec_cmd("playerctl play-pause"),                 { locked = true })
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"),                 { locked = true })
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"),                   { locked = true })
