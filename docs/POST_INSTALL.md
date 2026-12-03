# Post-install guide

You installed dotfles. Here is the shortest path from "files copied" to "desktop feels like mine".

## 1. Log into Hyprland

Log out of your current session and choose **Hyprland** in your display manager.

If you start from a TTY, fish autostarts Hyprland on `/dev/tty1` when `start-hyprland` or `Hyprland` is available.

On first login you should see the **dotfles welcome** window:

- keybind cheat sheet,
- post-install checklist,
- links to the local docs.

Open it again with `SUPER + SHIFT + W` or:

```sh
dotfles-welcome
```

## 2. Check the basics

Inside Hyprland:

```sh
dotfles-doctor
```

The doctor checks the compositor, bar, terminal, shell, launcher, fonts, screenshots, audio, scripts, and config files.

If you prefer reading the result in a terminal that stays open:

```sh
kitty -e sh -c 'dotfles-doctor; read -r _'
```

## 3. Configure monitors

Find your output names and modes:

```sh
hyprctl monitors all
```

Edit the only file you need for personal settings:

```sh
nvim ~/.config/hypr/user.lua
```

Example:

```lua
monitors = {
    { output = "DP-1",     mode = "1920x1080@240", position = "0x0",    scale = 1 },
    { output = "HDMI-A-1", mode = "1920x1080@144", position = "1920x0", scale = 1 },
},
```

Leave the list empty to let Hyprland auto-place every monitor with its preferred mode.

Apply changes:

```sh
hyprctl reload
```

## 4. Configure keyboard and touchpad

In `~/.config/hypr/user.lua`:

```lua
keyboard = {
    layout  = "us",
    variant = "",
    options = "",
},

touchpad = {
    natural_scroll = false,
    tap_to_click   = true,
},
```

List devices with:

```sh
hyprctl devices
```

## 5. Install a Nerd Font

The configs use **JetBrainsMono Nerd Font** glyphs. The installer installs your distro's JetBrains Mono package and, if the Nerd Font variant is still missing, offers to download it from the official Nerd Fonts release. Distro `jetbrains-mono` packages are plain JetBrains Mono, not Nerd Fonts.

Check:

```sh
fc-match "JetBrainsMono Nerd Font"
```

If the result is not JetBrains, install a Nerd Font package for your distro. See [DEPENDENCIES.md](DEPENDENCIES.md) and [DISTROS.md](DISTROS.md).

After installing:

```sh
fc-cache -f
```

## 6. Wallpapers

The installer copies wallpapers to:

```text
~/Pictures/Wallpapers/dotfles/
~/Pictures/Wallpapers/dotfles/optional/
```

The default Hyprlock wallpaper is:

```text
~/Pictures/Wallpapers/dotfles/hllwnight.png
```

Change it in `~/.config/hypr/hyprlock.conf` if you prefer another image.

Wallpapers are set with `awww`/`swww` when installed, otherwise with `swaybg` (part of the default packages):

```sh
awww img ~/Pictures/Wallpapers/dotfles/hllwnight.png
```

The autostart entry is `~/.local/bin/velocity-wallpaper-cycle`; it rotates everything in that folder, including `optional/`. Set a different interval with:

```sh
WALLPAPER_INTERVAL=600 ~/.local/bin/velocity-wallpaper-cycle
```

Remove the autostart line from `user.lua` if you do not want rotation.

## 7. Change keybinds

Add your own binds in `user.lua`:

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

See [KEYBINDS.md](KEYBINDS.md) for the defaults.

## 8. Fish shell

If you accepted the shell change, open a new terminal and confirm:

```sh
echo $SHELL
```

It should end in `/fish`.

If it did not change:

```sh
chsh -s "$(command -v fish)"
```

or run the installer again without `--no-shell`.

The package helper functions adapt to your distro:

```fish
update
pkg-install <package>
remove <package>
search <term>
clean
```

They use `doas` when present, otherwise `sudo`.

## 9. Optional Waybar animation

The animated CPU cat/skull modules are optional. They need the `Waycat` and `Skulltype` fonts, which are not bundled.

To enable the cat:

1. Install the Waycat font into `~/.local/share/fonts/`.
2. Run `fc-cache -f`.
3. Add this to the `modules-right` list in `~/.config/waybar/config.jsonc`:

```jsonc
"custom/cpucat"
```

4. Add the module definition:

```jsonc
"custom/cpucat": {
    "exec": "~/.config/waybar/scripts/run-catloop.sh",
    "format": "{}",
    "restart-interval": 5
}
```

5. Restart Waybar:

```sh
pkill waybar; waybar &
```

## 10. Read the local docs

The installer copies every guide to:

```text
~/.local/share/dotfles/docs/
```

Useful next reads:

- [Customization](CUSTOMIZATION.md)
- [Keybinds](KEYBINDS.md)
- [Troubleshooting](TROUBLESHOOTING.md)
- [Distributions](DISTROS.md)

## Updating

```sh
cd ~/dotfles
git pull
./setup.sh
```

Your `~/.config/hypr/user.lua` is preserved. Existing configs are backed up to a new timestamped folder, and `changes.txt` lists what changed.

## Restoring

```sh
ls ~/.local/state/dotfles/backups/
cat ~/.local/state/dotfles/latest/changes.txt
mkdir -p ~/.config/hypr
cp -a ~/.local/state/dotfles/latest/.config/hypr/. ~/.config/hypr/
```
