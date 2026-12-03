# Keybinds

Default binds are defined in `.config/hypr/hyprland.lua`. Add personal ones to `~/.config/hypr/user.lua` under `custom_binds`.

## Applications

| Keybind | Action |
|---|---|
| `SUPER + Return` | Terminal (kitty) |
| `SUPER + Space` | Launcher (fuzzel) |
| `SUPER + E` | File manager (yazi) |
| `SUPER + L` | Lock screen (hyprlock) |
| `SUPER + SHIFT + W` | Welcome / keybind cheat sheet |
| `SUPER + SHIFT + D` | Run `dotfles-doctor` |

## Windows

| Keybind | Action |
|---|---|
| `SUPER + Q` | Close the focused window |
| `SUPER + F` | Toggle fullscreen |
| `SUPER + V` | Toggle floating |
| `SUPER + P` | Toggle pseudo-tile |
| `SUPER + J` | Toggle split |
| `SUPER + Drag left mouse` | Move window |
| `SUPER + Drag right mouse` | Resize window |

## Focus

| Keybind | Action |
|---|---|
| `SUPER + Left` | Focus left |
| `SUPER + Right` | Focus right |
| `SUPER + Up` | Focus up |
| `SUPER + Down` | Focus down |
| `SUPER + ALT + H` | Focus left (vim alias) |
| `SUPER + ALT + L` | Focus right (vim alias) |
| `SUPER + ALT + K` | Focus up (vim alias) |
| `SUPER + ALT + J` | Focus down (vim alias) |

## Workspaces

| Keybind | Action |
|---|---|
| `SUPER + 1..0` | Switch to workspace 1–10 |
| `SUPER + SHIFT + 1..0` | Move the focused window to workspace 1–10 |
| `SUPER + Scroll down` | Next workspace |
| `SUPER + Scroll up` | Previous workspace |
| `SUPER + S` | Toggle the `magic` scratchpad |
| `SUPER + 3-finger horizontal swipe` | Switch workspaces |

## Screenshots and media

| Keybind | Action |
|---|---|
| `SUPER + SHIFT + S` | Select a region and copy it to the clipboard |
| `Print` | Copy the full screen to the clipboard |
| `ALT + ]` | Volume up 5% |
| `ALT + [` | Volume down 5% |
| `ALT + M` | Mute/unmute the default sink |
| `XF86AudioRaiseVolume` | Volume up |
| `XF86AudioLowerVolume` | Volume down |
| `XF86AudioMute` | Mute |
| `XF86AudioNext` | Next track |
| `XF86AudioPrev` | Previous track |
| `XF86AudioPlay` / `Pause` | Play/pause |
| `XF86MonBrightnessUp` | Brightness up |
| `XF86MonBrightnessDown` | Brightness down |

## Config

| Keybind | Action |
|---|---|
| `SUPER + SHIFT + R` | Reload Hyprland config |

## Adding your own

Edit `~/.config/hypr/user.lua`:

```lua
custom_binds = {
    { mods = "SUPER", key = "B", command = "firefox" },
    { mods = "SUPER + SHIFT", key = "T", command = "kitty -e btop" },
},
```

Then reload:

```sh
hyprctl reload
```

Check for conflicts with the default list above. `SUPER + L` is the lock screen, which is why the vim-style focus alias uses `SUPER + ALT + L`.
