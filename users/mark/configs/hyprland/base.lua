-- Hyprland Lua configuration (Hyprland 0.57+)
-- See https://wiki.hypr.land/configuring/

------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
  output = "",
  mode = "highres",
  position = "auto",
  scale = 1,
})
hl.monitor({
  output = "DP-4",
  mode = "highres",
  position = "-1920x0",
  scale = 1,
})

---------------------
---- MY PROGRAMS ----
---------------------

local terminal = "wezterm"
local browser = "firefox"
local fileManager = "ranger"
local menu = "wofi --show drun"

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
  hl.exec_cmd("~/state/nix/profiles/profile/libexec/polkit-kde-authentication-agent-1")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")

-----------------------
---- LOOK AND FEEL ----
-----------------------

-- See https://wiki.hypr.land/configuring/core/config-options/
hl.config({
  input = {
    kb_layout = "us",
    kb_variant = "",
    kb_model = "",
    kb_rules = "",

    follow_mouse = 1,

    touchpad = {
      natural_scroll = false,
      disable_while_typing = false,
    },

    sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.
  },

  general = {
    gaps_in = 5,
    gaps_out = 20,
    border_size = 2,
    col = {
      active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
      inactive_border = "rgba(595959aa)",
    },

    layout = "dwindle",

    -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
    allow_tearing = false,
  },

  decoration = {
    rounding = 10,

    blur = {
      enabled = true,
      size = 3,
      passes = 1,

      vibrancy = 0.1696,
    },
  },

  animations = {
    enabled = true,
  },

  dwindle = {
    -- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/
    -- pseudotile = true, -- master switch for pseudotiling. Enabling is bound to mainMod + P in the keybinds section below
    preserve_split = true, -- you probably want this
  },

  master = {
    -- See https://wiki.hypr.land/configuring/layouts/master-layout/
  },

  misc = {
    force_default_wallpaper = 0, -- Set to 0 to disable the anime mascot wallpapers
  },
})

-- Animations (https://wiki.hypr.land/configuring/core/animations/)
hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })

hl.animation({ leaf = "windows",     enabled = true, speed = 7,  bezier = "myBezier" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 7,  bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",      enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 8,  bezier = "default" })
hl.animation({ leaf = "fade",        enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 6,  bezier = "default" })

--------------------
---- WORKSPACES ----
--------------------

hl.on("workspace.created", function(workspace)
  if not workspace.is_empty then
    return
  end
  if workspace.id == 1 then
    hl.exec_cmd(terminal .. " && " .. terminal)
    hl.exec_cmd(browser)
  elseif workspace.id == 10 or workspace.name == "0" then
    hl.exec_cmd(terminal .. ' -c "develop nixos && $EDITOR" && ' .. terminal .. ' -c "develop nixos"')
  end
end)

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"
local moveMod = "SUPER"

-- See https://wiki.hypr.land/configuring/core/binds/ for more
hl.bind(mainMod .. " + Q",     hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C",     hl.dsp.window.close())
hl.bind(mainMod .. " + M",     hl.dsp.exit())
hl.bind(mainMod .. " + E",     hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + F",     hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + V",     hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R",     hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + P",     hl.dsp.window.pseudo())
hl.bind(mainMod .. " + SPACE", hl.dsp.layout("togglesplit")) -- dwindle

-- Move focus with moveMod + hjkl
hl.bind(moveMod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(moveMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(moveMod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(moveMod .. " + j", hl.dsp.focus({ direction = "down" }))

-- Move windows with SHIFT + moveMod + hjkl
hl.bind(moveMod .. " + SHIFT + h", hl.dsp.window.swap({ direction = "left" }))
hl.bind(moveMod .. " + SHIFT + l", hl.dsp.window.swap({ direction = "right" }))
hl.bind(moveMod .. " + SHIFT + k", hl.dsp.window.swap({ direction = "up" }))
hl.bind(moveMod .. " + SHIFT + j", hl.dsp.window.swap({ direction = "down" }))

-- Resize windows with CTRL + moveMod + hjkl
hl.bind(moveMod .. " + CTRL + h", hl.dsp.window.resize({ x = -50, y = 0,   relative = true }), { repeating = true })
hl.bind(moveMod .. " + CTRL + l", hl.dsp.window.resize({ x = 50,  y = 0,   relative = true }), { repeating = true })
hl.bind(moveMod .. " + CTRL + k", hl.dsp.window.resize({ x = 0,   y = -50, relative = true }), { repeating = true })
hl.bind(moveMod .. " + CTRL + j", hl.dsp.window.resize({ x = 0,   y = 50,  relative = true }), { repeating = true })

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
  local key = i % 10 -- 10 maps to key 0
  hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind("ALT + TAB",         hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SHIFT + ALT + TAB", hl.dsp.focus({ workspace = "e-1" }))

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Multimedia & laptop keys
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("pamixer -i 5"),                  { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("pamixer -d 5"),                  { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("pamixer --default-source -m"),   { locked = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("pamixer -t"),                    { locked = true })
hl.bind("XF86AudioPlay",         hl.dsp.exec_cmd("playerctl play-pause"),          { locked = true })
hl.bind("XF86AudioPause",        hl.dsp.exec_cmd("playerctl play-pause"),          { locked = true })
hl.bind("XF86AudioNext",         hl.dsp.exec_cmd("playerctl next"),                { locked = true })
hl.bind("XF86AudioPrev",         hl.dsp.exec_cmd("playerctl previous"),            { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s +5%"),           { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 5%-"),           { locked = true, repeating = true })
hl.bind("XF86RFKill",            hl.dsp.exec_cmd("rfkill toggle all"),             { locked = true })
