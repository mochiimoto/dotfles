# Hyprland

This directory contains the Hyprland desktop configuration and the Hyprlock screen-locker configuration.

## Files

- `hyprland.lua` — compositor defaults: monitors, environment, appearance, animations, rules, keybinds, and startup.
- `user.lua` — your personal settings. The installer creates it once from `user.lua.example` and never overwrites it.
- `user.lua.example` — the shipped default; `user.lua` is copied from it on first install.
- `hyprlock.conf` — lock-screen appearance.

## Requirements

Install Hyprland **0.57 or newer**, because this configuration uses Hyprland's native Lua format. Hyprlock is used for the lock screen.

## Personal settings

Edit `~/.config/hypr/user.lua` for:

- terminal, file manager, menu, and lock commands,
- keyboard layout and options,
- monitors and scaling,
- cursor theme and size,
- touchpad behavior,
- autostart commands,
- extra keybinds,
- the first-login welcome window.

The main config loads `user.lua` defensively. A broken `user.lua` falls back to defaults instead of leaving you without a compositor.

## Monitors

List your outputs:

```sh
hyprctl monitors all
```

Then set them in `user.lua`. An empty `monitors` table auto-places every display with its preferred mode.

## Wallpaper

Hyprlock uses `~/Pictures/Wallpapers/dotfles/hllwnight.png`, which the installer provides. Change the `path` in `hyprlock.conf` if you prefer another image.

## Apply changes

```sh
hyprctl reload
```

or press `SUPER + SHIFT + R`. Environment variable and monitor changes are best applied by logging out and back in.

## Keybinds

See [docs/KEYBINDS.md](../../docs/KEYBINDS.md) for the full list, including the welcome screen (`SUPER + SHIFT + W`) and `dotfles-doctor` (`SUPER + SHIFT + D`).
