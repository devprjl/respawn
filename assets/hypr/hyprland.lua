-- Hyprland config. Super (the Windows key) = windows and desktop, Alt = tabs and panes inside apps.
local scripts = os.getenv("HOME") .. "/.config/hypr/scripts/"

-- Any screen: highest refresh rate. respawn adds one exact line per connected screen below, because
-- "highrr" may pick a lower resolution. See `hyprctl monitors` for names and modes, for example:
-- hl.monitor({ output = "NAME", mode = "2560x1440@170", position = "0x0", scale = 1 })
hl.monitor({ output = "", mode = "highrr", position = "auto", scale = 1 })

hl.env("XCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Adwaita")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")

-- The bar, launcher, notifications, lock screen and password prompts are one program: DMS.
-- systemd starts it with the session (dms.service) and restarts it if it ever crashes.
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP QT_QPA_PLATFORMTHEME XCURSOR_THEME XCURSOR_SIZE")
end)
local function dms(call) return hl.dsp.exec_cmd("dms ipc call " .. call) end

hl.config({
    general = {
        gaps_in = 5,                                                  -- 10 between windows
        gaps_out = { top = 5, right = 5, bottom = 8, left = 5 },
        border_size = 2,
        col = { active_border = "rgb(EDEDED)", inactive_border = "rgb(2A2A2A)" },
        layout = "dwindle",
        resize_on_border = true,
    },
    decoration = {
        rounding = 8, shadow = { enabled = false },
        blur = { enabled = true, size = 6, passes = 2 },              -- only see-through menus use it, windows are opaque
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true, force_split = 2 },             -- new windows go right/below
    scrolling = { column_width = 0.5, fullscreen_on_one_column = true },
    group = {
        col = { border_active = "rgb(EDEDED)", border_inactive = "rgb(2A2A2A)" },
        groupbar = {
            font_family = "Iosevka Nerd Font Mono", font_size = 12, height = 18,
            text_color = "rgb(EDEDED)",
            col = { active = "rgb(EDEDED)", inactive = "rgb(444444)" },
        },
    },
    input = { kb_layout = "us", follow_mouse = 1, accel_profile = "flat", sensitivity = -0.2 },  -- no mouse acceleration
    cursor = { no_warps = true },
    misc = {
        disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0,
        background_color = "rgb(0A0A0A)", focus_on_activate = true, vrr = 2,  -- variable refresh in fullscreen
    },
    ecosystem = { no_update_news = true, no_donation_nag = true },
})

hl.window_rule({ name = "no-maximize", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({ name = "dialogs", match = { modal = true }, float = true, center = true })

-- animations: everything about 0.15 s (speed is in tenths of a second)
hl.curve("snap", { type = "bezier", points = { { 0.2, 0.9 }, { 0.2, 1 } } })
hl.animation({ leaf = "global", enabled = true, speed = 1.5, bezier = "snap" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 1.5, bezier = "snap", style = "popin 92%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.2, bezier = "snap", style = "popin 92%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.5, bezier = "snap", style = "slidefade 8%" })
hl.animation({ leaf = "borderangle", enabled = false })

-- colors come from the DMS theme and change with light/dark
pcall(require, "dms.colors")

-- helpers ------------------------------------------------------------------
local function scrolling()
    local ws = hl.get_active_workspace()
    return ws ~= nil and ws.tiled_layout == "scrolling"
end
-- run one action in the scrolling layout, another in dwindle (nil = do nothing)
local function by_layout(on_scrolling, on_dwindle)
    return function()
        local d = scrolling() and on_scrolling or (not scrolling() and on_dwindle or nil)
        if d then hl.dispatch(d) end
    end
end
local function run(cmd) return hl.dsp.exec_cmd(cmd) end

-- focus, move, resize --------------------------------------------------------
local dirs = { H = "left", J = "down", K = "up", L = "right" }
local grow = { L = { 60, 0 }, H = { -60, 0 }, J = { 0, 60 }, K = { 0, -60 } }
for key, dir in pairs(dirs) do
    hl.bind("SUPER + " .. key, hl.dsp.focus({ direction = dir }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
    local by_pixels = hl.dsp.window.resize({ x = grow[key][1], y = grow[key][2], relative = true })
    local by_column = (key == "L" and hl.dsp.layout("colresize +0.05")) or (key == "H" and hl.dsp.layout("colresize -0.05"))
    hl.bind("CTRL + SUPER + " .. key, by_layout(by_column or by_pixels, by_pixels), { repeating = true })
end
hl.bind("CTRL + SUPER + SHIFT + H", by_layout(hl.dsp.layout("swapcol l"), hl.dsp.window.move({ direction = "left" })))
hl.bind("CTRL + SUPER + SHIFT + L", by_layout(hl.dsp.layout("swapcol r"), hl.dsp.window.move({ direction = "right" })))
hl.bind("CTRL + SUPER + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
hl.bind("CTRL + SUPER + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind("ALT + Tab", hl.dsp.focus({ last = true }))   -- also on Alt+Tab, as everywhere else
hl.bind("SUPER + Tab", hl.dsp.focus({ last = true }))

-- workspaces -----------------------------------------------------------------
for i = 1, 10 do
    local key = i % 10
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end
hl.bind("CTRL + SUPER + Tab", hl.dsp.focus({ workspace = "previous" }))
hl.bind("SUPER + SHIFT + Space", function()                              -- dwindle <-> scrolling
    local ws = hl.get_active_workspace()
    if ws == nil or ws.special then return end
    hl.workspace_rule({ workspace = tostring(ws.id), layout = scrolling() and "dwindle" or "scrolling" })
end)
hl.bind("SUPER + SHIFT + O", dms("hypr toggleOverview"))                  -- overview of all workspaces

-- monitors -------------------------------------------------------------------
hl.bind("CTRL + SUPER + period", hl.dsp.focus({ monitor = "+1" }))
hl.bind("CTRL + SUPER + comma", hl.dsp.focus({ monitor = "-1" }))
for key, dir in pairs({ A = "l", D = "r", W = "u", S = "d" }) do
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.workspace.move({ monitor = dir }))
end

-- layout ---------------------------------------------------------------------
hl.bind("SUPER + T", by_layout(nil, hl.dsp.layout("togglesplit")))
hl.bind("SUPER + P", by_layout(nil, hl.dsp.layout("swapsplit")))
hl.bind("SUPER + SHIFT + B", function()                                  -- balance sizes
    if scrolling() then return hl.dispatch(hl.dsp.layout("colresize all 0.5")) end
    local current, ws = hl.get_active_window(), hl.get_active_workspace()
    if current == nil or ws == nil then return end
    for _, w in pairs(hl.get_windows()) do                             -- even out every split on this workspace
        if w.workspace ~= nil and w.workspace.id == ws.id and not w.floating then
            hl.dispatch(hl.dsp.focus({ window = "address:" .. w.address }))
            hl.dispatch(hl.dsp.layout("splitratio 1 exact"))
        end
    end
    hl.dispatch(hl.dsp.focus({ window = "address:" .. current.address }))
end)
hl.bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind("CTRL + SUPER + S", by_layout(hl.dsp.layout("consume_or_expel prev"), nil))    -- stack (scrolling only, as on macOS)
hl.bind("CTRL + SUPER + U", by_layout(hl.dsp.layout("promote"), nil))    -- unstack
hl.bind("CTRL + SUPER + W", hl.dsp.group.toggle())                       -- tabbed group

-- windows --------------------------------------------------------------------
hl.bind("SUPER + V", function()                                          -- float (centered) / tile again
    local w, m = hl.get_active_window(), hl.get_active_monitor()
    if w == nil then return end
    local was_floating = w.floating
    hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
    if not was_floating and m ~= nil then
        hl.dispatch(hl.dsp.window.resize({ x = math.floor(m.width / m.scale * 0.6), y = math.floor(m.height / m.scale * 0.65) }))
        hl.dispatch(hl.dsp.window.center())
    end
end)
hl.bind("SUPER + q", hl.dsp.window.close())
hl.bind("SUPER + SHIFT + R", function()                                  -- raise all floating windows
    for _, w in pairs(hl.get_windows()) do
        if w.floating then hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top", window = "address:" .. w.address })) end
    end
end)
hl.bind("SUPER + grave", hl.dsp.workspace.toggle_special("pad"))         -- scratchpad
hl.bind("SUPER + SHIFT + grave", hl.dsp.window.move({ workspace = "special:pad", follow = false }))
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- launchers and system -------------------------------------------------------
hl.bind("SUPER + Return", run("kitty"))
hl.bind("ALT + Space", run("~/.config/hypr/scripts/menu"))
hl.bind("CTRL + SUPER + Space", run("~/.config/hypr/scripts/menu"))
hl.bind("SUPER + R", run("~/.config/hypr/scripts/menu"))
hl.bind("SUPER + E", run(scripts .. "files"))                            -- find a file
hl.bind("SUPER + SHIFT + E", run("nautilus --new-window"))                     -- file manager
hl.bind("SUPER + SHIFT + T", dms("themeSwitch toggle"))                        -- light <-> dark, everywhere
hl.bind("SUPER + slash", run("kitty --class guide -e glow -p " .. os.getenv("HOME") .. "/.local/share/respawn/guide.md"))
hl.bind("SUPER + A", dms("control-center toggle"))                     -- Wi-Fi, Bluetooth, sound
hl.bind("SUPER + N", dms("notifications toggle"))
hl.bind("SUPER + W", dms("dash toggle wallpaper"))                     -- wallpaper picker
hl.bind("SUPER + C", dms("clipboard toggle"))                          -- clipboard history
hl.bind("CTRL + SHIFT + Escape", dms("processlist focusOrToggle"))     -- task manager
hl.bind("SUPER + comma", dms("settings focusOrToggle"))
hl.bind("SUPER + Escape", dms("lock lock"))
hl.bind("CTRL + ALT + Delete", dms("powermenu toggle"))
hl.bind("Print", run([[grim -g "$(slurp)" - | swappy -f -]]))          -- area: draw on it, copy or save
hl.bind("SHIFT + Print", run([[grim "$HOME/Downloads/$(date +%F_%H-%M-%S).png"]]))
hl.layer_rule({ name = "theme-fade", match = { namespace = "dms:theme-fade" }, no_anim = true })
hl.window_rule({ name = "guide", match = { class = "guide" }, float = true, center = true, size = "1300 1000" })

local held = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", dms("audio increment 5"), held)
hl.bind("XF86AudioLowerVolume", dms("audio decrement 5"), held)
hl.bind("XF86AudioMute", dms("audio mute"), { locked = true })
hl.bind("XF86AudioMicMute", dms("audio micmute"), { locked = true })
hl.bind("XF86AudioPlay", run("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", run("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", run("playerctl previous"), { locked = true })
