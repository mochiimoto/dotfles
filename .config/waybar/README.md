# Waybar

Waybar provides the status bar for a Wayland session.

## Files

- `config.jsonc` — modules, order, and module settings.
- `style.css` — layout, typography, and Tokyo Night colors.
- `scripts/` — optional helper scripts for the animated CPU modules.

## Requirements

Install Waybar and Bash. The animated CPU modules use `awk`, `bc`, and `/proc/stat`; install `bc` if you enable them. The bar uses Nerd Font glyphs, so install a compatible font.

## Default modules

Left: `custom/dotfles`, `hyprland/workspaces`, separator, `mpris`.

Center: `hyprland/window`.

Right: `wireplumber`, separator, `cpu`, separator, `memory`, separator, `disk`, separator, `network`, separator, `clock`, separator, `tray`.

All modules are cross-distro. There are no hardcoded usernames, distro names, or machine-specific paths.

## Optional animation

`run-catloop.sh` starts `catloop.sh` for the animated CPU cat. `skull.sh` is an alternate animation. They need the `Waycat` / `Skulltype` fonts, which are not bundled.

Enable one by adding it to `modules-right` and adding a module definition:

```jsonc
"custom/cpucat": {
    "exec": "~/.config/waybar/scripts/run-catloop.sh",
    "format": "{}",
    "restart-interval": 5
}
```

Then restart Waybar:

```sh
pkill waybar; waybar &
```

## Customize

Edit `config.jsonc` for modules and `style.css` for presentation. The optional battery and Bluetooth blocks are commented at the bottom of the config. See [docs/CUSTOMIZATION.md](../../docs/CUSTOMIZATION.md).

## Reload

```sh
pkill waybar; waybar &
```
