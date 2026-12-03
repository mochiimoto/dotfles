# Installation guide

## Before you begin

1. Read the main [README](../README.md) and skim [POST_INSTALL.md](POST_INSTALL.md).
2. Make sure you have a working network connection if you want the installer to install packages.
3. Keep your own copy of anything important. The installer creates a timestamped backup, but a second backup is never a bad idea.
4. Run the installer as your **normal user**. It asks for privileges only when the package manager or `chsh` needs them.
5. On Alpine, install bash first: `doas apk add bash`.

## Quick install

```sh
git clone https://github.com/mochiimoto/dotfles.git ~/dotfles
cd ~/dotfles
./setup.sh
```

The installer prints a plan, then asks once before changing anything. It never starts Hyprland, Waybar, a wallpaper loop, or a notification daemon.

`./install.sh` is an alias for `./setup.sh`.

## What the installer changes

| Area | Action |
|---|---|
| Packages | Installs the base, Hyprland, font, and optional groups for the detected package manager |
| Configs | Merges `.config/*` into `~/.config/` |
| Backups | Copies existing component folders to `~/.local/state/dotfles/backups/<timestamp>/` |
| Wallpapers | Installs to `~/Pictures/Wallpapers/dotfles/` and `optional/` |
| Fonts | Installs bundled font files, if any, and offers to download JetBrainsMono Nerd Font from the official Nerd Fonts release when it is missing |
| Scripts | Copies helpers to `~/.local/bin/` and runs `chmod +x` |
| Docs | Copies guides to `~/.local/share/dotfles/docs/` |
| Personal settings | Writes `~/.config/hypr/user.lua` from your answers |
| Shell | Offers to change your login shell to fish |
| Audit | Writes `changes.txt` and an install log |

`user.lua` is created once from `user.lua.example` and never overwritten. If you already have one, the installer leaves it alone (a backup of the whole `hypr` folder is still taken when other files in it change).

## Options

```sh
./setup.sh                 # guided install
./setup.sh -y              # accept defaults, no confirmation prompt
./setup.sh --dry-run       # show the plan only
./setup.sh --no-packages   # copy configs/assets only
./setup.sh --no-config     # install packages only
./setup.sh --no-assets     # copy configs/scripts/docs but skip wallpapers/fonts
./setup.sh --no-scripts    # copy configs but skip ~/.local/bin helpers
./setup.sh --no-shell      # do not offer to change the login shell
./setup.sh --shell         # change the login shell to fish without asking (useful with -y)
./setup.sh --no-customize  # do not ask about keyboard/terminal/monitors
./setup.sh -v              # verbose shell tracing
./setup.sh --version
./setup.sh --help
```

### Extra packages

```sh
DOTFLES_EXTRA_PACKAGES="firefox discord" ./setup.sh
```

The extra names are passed to your distro's package manager. They are not translated between package naming schemes.

## Interactive setup

Unless you pass `--yes`, `--no-customize`, or run without a terminal, the installer asks:

- keyboard layout (default `us`),
- terminal command (default `kitty`),
- whether to show the welcome/keybind window on login,
- whether to configure monitors now.

The monitor wizard accepts an output name, mode, position, and scale for each display. You can skip it and edit `~/.config/hypr/user.lua` later after running `hyprctl monitors all`.

## Non-interactive install

```sh
./setup.sh --yes
```

This uses:

- automatic monitor placement,
- `us` keyboard layout,
- kitty terminal,
- welcome window enabled,
- package installation enabled,
- login shell unchanged (add `--shell` to switch to fish; `chsh` may ask for your password),
- JetBrainsMono Nerd Font downloaded from the official release if it is missing.

For a completely config-only automated install:

```sh
./setup.sh --yes --no-packages --no-shell
```

## Distribution notes

The installer detects the package manager, not the distro name. That means derivatives generally work.

| Manager | Detected on | Notes |
|---|---|---|
| `pacman` | Arch, Artix, EndeavourOS, CachyOS | Best-supported path |
| `dnf` | Fedora, Nobara | Best-supported path |
| `rpm-ostree` | Silverblue, Bazzite, immutable Fedora | Packages are layered; reboot required |
| `apt` | Debian, Ubuntu, Pop!_OS, Mint | Hyprland/Yazi may need a newer release or community repo |
| `apk` | Alpine | Enable community repo; install bash first |
| `moss` | Aeryn OS | Best effort; package names are evolving |
| `emerge` | Gentoo | Best effort; Hyprland is in the GURU overlay |

See [DISTROS.md](DISTROS.md) for exact commands and caveats.

## Missing packages

Package names differ between distributions. If a group fails, the installer retries each package individually and prints the ones that could not be resolved. The configs are still installed.

To finish later:

```sh
# install the missing tools with your package manager, then:
cd ~/dotfles
./setup.sh --no-config
```

## After installation

1. Log out and choose **Hyprland** in your display manager.
2. Read [POST_INSTALL.md](POST_INSTALL.md).
3. Run `dotfles-doctor` inside the Hyprland session.
4. Edit `~/.config/hypr/user.lua` for monitors and keybinds.

## Reinstalling and updating

```sh
cd ~/dotfles
git pull
./setup.sh
```

Your existing configs are backed up again, `user.lua` is preserved, and a new `changes.txt` is written.

## Restoring a backup

```sh
# See available backups
ls -1 ~/.local/state/dotfles/backups/

# Restore one component
mkdir -p ~/.config/hypr
cp -a ~/.local/state/dotfles/backups/<timestamp>/.config/hypr/. ~/.config/hypr/

# Or use the latest symlink
mkdir -p ~/.config/hypr
cp -a ~/.local/state/dotfles/latest/.config/hypr/. ~/.config/hypr/
```

Review `~/.local/state/dotfles/latest/changes.txt` before restoring if you only want a single file back.
