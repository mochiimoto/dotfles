# Fastfetch

Fastfetch displays a compact summary of the current machine in the terminal.

## Files

- `config.jsonc` — layout, modules, colors, and image settings.
- `imager.png` — image asset displayed by Fastfetch.

## Requirements

Install `fastfetch`. The image backend is configured for Kitty graphics, so the image may not appear in terminals without compatible graphics support. Remove the `logo` block if you prefer a text-only output.

## Customize

The config is distro-neutral: OS, kernel, window manager, shell, terminal, hardware, and disk are read from the running system. Edit `config.jsonc` to change modules, labels, colors, or image placement.

Useful checks:

```sh
fastfetch
fastfetch --gen-config
```
