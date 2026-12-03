# Troubleshooting

## Start here

Inside a graphical session:

```sh
dotfles-doctor
```

It checks commands, fonts, scripts, wallpapers, docs, and your login shell. If you cannot open a terminal, switch to a TTY (`Ctrl+Alt+F2`) and run it there.

## Hyprland will not start

Check the log:

```sh
cat ~/.local/share/hyprland/hyprland.log
```

or start it directly from a TTY for live output:

```sh
Hyprland
```

Common causes:

- **Old Hyprland version.** This config uses the Lua configuration introduced in Hyprland 0.57. On older versions, use a `hyprland.conf`-based config instead.
- **Missing GPU drivers or a Wayland session already running.** Start Hyprland from a TTY, not from inside another Wayland session.
- **`user.lua` syntax error.** `hyprland.lua` catches a failed `require("user")` and falls back to defaults, but a valid-looking table with wrong values can still break a setting. Temporarily move the file:

```sh
mv ~/.config/hypr/user.lua ~/.config/hypr/user.lua.bak
Hyprland
```

## `user.lua` changes do nothing

Reload the compositor:

```sh
hyprctl reload
```

Some values (monitors, environment variables) are best applied by logging out and back in. Check the config is actually being read:

```sh
hyprctl monitors all
hyprctl devices
```

## "Nerd Font glyphs show as boxes"

The configs expect **JetBrainsMono Nerd Font**.

```sh
fc-match "JetBrainsMono Nerd Font"
```

If the result is not JetBrains, rerun `./setup.sh --no-packages` and accept the Nerd Font download, or install it yourself (see [DEPENDENCIES.md](DEPENDENCIES.md)), then:

```sh
fc-cache -f
```

Restart kitty and Waybar afterward.

## Waybar does not appear

Start it manually to see the error:

```sh
waybar
```

- If a module name is unknown, Waybar prints a warning and may exit. Comment out the module in `~/.config/waybar/config.jsonc`.
- `custom/sep` uses `interval: "once"`, which is supported.
- Restart after editing:

```sh
pkill waybar; waybar &
```

## No notifications

```sh
mako
```

If it is already running, restart it:

```sh
pkill mako; mako &
```

The config lives in `~/.config/mako/config`.

## No wallpaper

The cycle uses `awww` or `swww` when installed, otherwise `swaybg`:

```sh
command -v awww || command -v swww || command -v swaybg
```

Install one of them, then start the cycle manually to test:

```sh
~/.local/bin/velocity-wallpaper-cycle
```

The script also reads `DOTFILES_WALLPAPERS` if you keep images elsewhere:

```sh
DOTFILES_WALLPAPERS=~/Pictures/walls ~/.local/bin/velocity-wallpaper-cycle
```

For a static wallpaper without a daemon-based cycle:

```sh
swaybg -i ~/Pictures/Wallpapers/dotfles/hllwnight.png -m fill
```

Remove the wallpaper autostart entry from `user.lua` if you switch approaches.

## Screenshots do not work

Check the pieces:

```sh
command -v grim
command -v slurp
command -v wl-copy
```

The region bind is:

```sh
grim -g "$(slurp -d)" - | wl-copy
```

If `slurp` opens but nothing is copied, make sure `wl-clipboard` is installed.

## Audio keys do nothing

Check PipeWire and WirePlumber:

```sh
systemctl --user status pipewire wireplumber   # systemd only
pgrep -a 'pipewire|wireplumber'                # any init
wpctl status
```

On systems without systemd (Artix/OpenRC, Alpine), `dotfles-session` starts `pipewire`, `wireplumber` and `pipewire-pulse`. Make sure `~/.local/bin/dotfles-session` is in the `autostart` list in `user.lua` (older files need it added by hand), or run it yourself:

```sh
~/.local/bin/dotfles-session
```

Test manually:

```sh
wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+
```

## GUI apps never ask for a password (polkit)

You need a polkit authentication agent running. `dotfles-session` starts `hyprpolkitagent` (or a GNOME/MATE/KDE agent if that is what you have). Check:

```sh
pgrep -a polkit
~/.local/bin/dotfles-session
```

## Brightness keys do nothing

```sh
command -v brightnessctl
```

Your user may need access to the backlight device. Follow your distribution's udev/polkit guidance for `brightnessctl`, or add a rule for the `video` group.

## Fish helpers fail

The helpers use `doas` when present, otherwise `sudo`:

```sh
type -q doas; and echo doas; or echo sudo
```

Run the relevant command to see the error:

```sh
update
pkg-install ripgrep
```

On Alpine, install `bash` first because some helper scripts use bash:

```sh
doas apk add bash
```

## Login shell did not change

`--yes` and non-interactive runs never change the login shell; use `./setup.sh --shell` or:

```sh
echo $SHELL
```

If it is not fish:

```sh
chsh -s "$(command -v fish)"
```

Ensure the fish binary is listed in `/etc/shells`:

```sh
grep fish /etc/shells
```

If not, add it with your package manager or administrator privileges, then retry.

## A package was missing during install

The installer prints a "Packages that need attention" section and records the run in the install log. Install the missing tools with your package manager, then apply configs only:

```sh
cd ~/dotfles
./setup.sh --no-config
```

See [DISTROS.md](DISTROS.md) for repository requirements.

## Restore a previous config

List backups:

```sh
ls -1 ~/.local/state/dotfles/backups/
cat ~/.local/state/dotfles/latest/changes.txt
```

Restore one component:

```sh
mkdir -p ~/.config/hypr
cp -a ~/.local/state/dotfles/latest/.config/hypr/. ~/.config/hypr/
```

Restore everything that was backed up:

```sh
cp -a ~/.local/state/dotfles/latest/.config/. ~/.config/
```

Logs are in `~/.local/state/dotfles/logs/`.

## Installer refused to run

The installer must run as your normal user, not as root:

```sh
./setup.sh
```

It asks for privileges only when the package manager or `chsh` needs them. If you used `sudo ./setup.sh`, rerun without `sudo`.

## Dry run and partial installs

```sh
./setup.sh --dry-run        # preview, change nothing
./setup.sh --no-packages    # configs only
./setup.sh --no-config      # packages only
./setup.sh --no-shell       # leave the login shell alone
```

## Still stuck

Collect the useful facts:

```sh
dotfles-doctor
cat ~/.local/state/dotfles/latest/changes.txt
cat ~/.local/state/dotfles/logs/install-*.log | tail -50
```

Then open an issue with those outputs and your distribution/version.
