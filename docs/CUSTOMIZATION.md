# Customization

Everything here is meant to be edited. This guide covers the personal settings you are most likely to change first.

## The one file to rule them all: `user.lua`

`~/.config/hypr/user.lua` is the supported place for your own Hyprland settings. The installer creates it once from `user.lua.example` and never overwrites it.

```lua
return {
    -- Programs
    terminal     = "kitty",
    file_manager = "kitty -e yazi",
    menu         = "fuzzel",
    lock         = "hyprlock",

    -- Keyboard
    keyboard = {
        layout  = "us",
        variant = "",
        options = "",
    },

    -- Monitors (empty table = auto-place every display)
    monitors = {
        -- { output = "DP-1", mode = "1920x1080@240", position = "0x0", scale = 1 },
    },

    -- Cursor and touchpad
    cursor   = { theme = "Adwaita", size = 24 },
    touchpad = { natural_scroll = false, tap_to_click = true },

    -- First-login welcome window
    welcome = true,

    -- Commands started with Hyprland
    autostart = {
        "waybar",
        "mako",
        "~/.local/bin/velocity-wallpaper-cycle",
    },

    -- Extra keybinds
    custom_binds = {
        -- { mods = "SUPER", key = "B", command = "firefox" },
    },
}
```

Apply changes with `hyprctl reload`, or `SUPER + SHIFT + R`.

### Monitors

Find your outputs and modes:

```sh
hyprctl monitors all
```

Then list them in `user.lua`. Order matters; the first entry is placed first.

```lua
monitors = {
    { output = "DP-1",     mode = "1920x1080@240", position = "0x0",    scale = 1 },
    { output = "HDMI-A-1", mode = "1920x1080@144", position = "1920x0", scale = 1 },
    { output = "eDP-1",    mode = "preferred",     position = "auto",   scale = 1.25 },
},
```

Leave the table empty to let Hyprland place every monitor at its preferred mode.

### Keyboard and touchpad

```sh
hyprctl devices
```

```lua
keyboard = {
    layout  = "us",
    variant = "",
    options = "ctrl:nocaps",
},

touchpad = {
    natural_scroll = true,
    tap_to_click   = true,
},
```

### Extra keybinds

```lua
custom_binds = {
    { mods = "SUPER", key = "B", command = "firefox" },
    { mods = "SUPER + SHIFT", key = "T", command = "kitty -e btop" },
},
```

Avoid the defaults listed in [KEYBINDS.md](KEYBINDS.md). `SUPER + L` is the lock screen.

### Autostart

`autostart` is a list of shell commands. `~/.local/bin/dotfles-session` starts the polkit agent, PipeWire/WirePlumber on non-systemd systems, and nm-applet; if your `user.lua` predates it, add it to the list yourself. Remove the wallpaper cycle if you want a fixed wallpaper. Add your own daemons or startup apps:

```lua
autostart = {
    "waybar",
    "mako",
    "~/.local/bin/dotfles-session",
    "blueman-applet",
},
```

### Welcome window

```lua
welcome = false
```

Disables the first-login cheat sheet. You can still open it with `SUPER + SHIFT + W`.

## Hyprland defaults

The full desktop config lives in `.config/hypr/hyprland.lua`. Edit it in the repository if you want to change defaults that should apply to every machine you install on.

Common defaults:

| Setting | Location |
|---|---|
| Gaps, borders, opacity | `hl.config({ general = ..., decoration = ... })` |
| Animations and curves | `hl.curve(...)` and `hl.animation(...)` |
| Window and layer rules | `hl.window_rule(...)` / `hl.layer_rule(...)` |
| Default keybinds | `hl.bind(...)` |
| Autostart and welcome | `hl.on("hyprland.start", ...)` |

## Waybar

- Modules and layout: `~/.config/waybar/config.jsonc`
- Colors and spacing: `~/.config/waybar/style.css`

The default bar shows workspaces, window title, media, volume, CPU, memory, disk, network, clock, and tray. Optional battery and Bluetooth blocks are commented at the bottom of the config.

Restart after editing:

```sh
pkill waybar; waybar &
```

## Kitty

- Main settings: `~/.config/kitty/kitty.conf`
- Colors: `~/.config/kitty/current-theme.conf`

The theme is Tokyo Night. Change `font_family` in `kitty.conf` if you prefer another Nerd Font.

Reload with `ctrl+shift+F5` or restart kitty.

## Fish

`~/.config/fish/config.fish` contains:

- the prompt,
- Tokyo Night syntax colors,
- `update`, `install`, `remove`, `search`, and `clean` helpers that detect your package manager,
- `ls`/`ll` aliases with a `tree` fallback,
- zoxide initialization,
- Hyprland TTY autostart.

The helpers use `doas` when available, otherwise `sudo`. No hardcoded privilege command is required.

Reload:

```fish
source ~/.config/fish/config.fish
```

## Fuzzel

`~/.config/fuzzel/fuzzel.ini` controls the launcher. The default is a centered Tokyo Night panel with a 2px border.

## Yazi

- `~/.config/yazi/yazi.toml` — behavior
- `~/.config/yazi/keymap.toml` — keys
- `~/.config/yazi/theme.toml` — colors

## Fastfetch

`~/.config/fastfetch/config.jsonc` is distro-neutral. It reads the OS, kernel, WM, shell, terminal, hardware, and disk from the running system.

## Neovim

LazyVim configuration lives under `~/.config/nvim/lua/`. Add plugin specs in `lua/plugins/`.

## Wallpapers

Installed locations:

```text
~/Pictures/Wallpapers/dotfles/
~/Pictures/Wallpapers/dotfles/optional/
```

The lock screen uses `~/Pictures/Wallpapers/dotfles/hllwnight.png`. Change the `path` in `~/.config/hypr/hyprlock.conf` if you prefer another image.

Wallpaper cycling is handled by `~/.local/bin/velocity-wallpaper-cycle` and uses `awww`/`swww` when installed and falls back to `swaybg`:

```sh
WALLPAPER_INTERVAL=600 ~/.local/bin/velocity-wallpaper-cycle
```

## Keeping your changes across updates

The installer merges `.config/*` and backs up existing component folders before doing so. Your `user.lua` is preserved automatically.

If you edit files other than `user.lua`, commit them to your own fork or keep a copy before running `./setup.sh` again. Review the new `changes.txt` afterward.
