# Mako

Mako is the notification daemon used by the Hyprland session.

## File

- `config` — font, colors, size, timeout, grouping, and urgency styling.

## Requirements

Install Mako. The default configuration uses JetBrainsMono Nerd Font and the Tokyo Night palette.

## Apply changes

Restart Mako after editing:

```sh
pkill mako; mako &
```

## Notes

- `anchor=top-right` matches the Waybar tray area.
- Critical notifications stay on screen until dismissed.
- `mako` is in the default Hyprland autostart list.
