<p align="center">
  <img src="assets/banner.png" alt="dotfles — a Tokyo Night Hyprland desktop" width="100%">
</p>

<h1 align="center">Mochii // dotfles</h1>

<p align="center">
  A Tokyo Night Hyprland desktop that installs cleanly, backs up your old configs,<br>
  and tells you exactly what changed.
</p>

<p align="center">
  <a href="https://hypr.land"><img alt="Hyprland 0.57+" src="https://img.shields.io/badge/Hyprland-0.57%2B-bb9af7?style=flat-square"></a>
  <img alt="Wayland" src="https://img.shields.io/badge/Wayland-ready-7aa2f7?style=flat-square">
  <img alt="Fish shell" src="https://img.shields.io/badge/shell-fish-9ece6a?style=flat-square">
  <img alt="Distros" src="https://img.shields.io/badge/distros-Arch%20%C2%B7%20Fedora%20%C2%B7%20Debian%20%C2%B7%20Alpine%20%C2%B7%20AerynOS%20%C2%B7%20Gentoo-0db9d7?style=flat-square">
</p>

---

## Why dotfles?

- **Clone, run, done.** One script installs packages, copies configs, makes helpers executable, and offers to switch your shell to fish.
- **Nothing gets silently destroyed.** Existing config folders are copied to a timestamped backup before merging, and `changes.txt` records every added, overwritten, and preserved file.
- **Your settings survive updates.** Monitors, keyboard layout, keybinds, autostart, and terminal choice live in `~/.config/hypr/user.lua`. Re-running the installer keeps that file.
- **Works beyond one distro.** Arch, Fedora, Debian/Ubuntu, Alpine, Aeryn OS, and Gentoo package managers are detected automatically.
- **A welcome screen, not a scavenger hunt.** The first Hyprland login shows the keybind cheat sheet and post-install checklist.
- **Cross-distro shell helpers.** Fish uses `doas` when available and falls back to `sudo`, with package commands that match the detected distro.

## Supported distributions

| Family | Examples | Package manager | Status |
|---|---|---|---|
| Arch | Arch, Artix (OpenRC ok), EndeavourOS, CachyOS | `pacman` | ✅ Full package set |
| Fedora | Fedora, Nobara | `dnf` | ✅ Full package set |
| Debian / Ubuntu | Debian, Ubuntu, Pop!_OS, Linux Mint | `apt` | ⚠️ Configs install; Hyprland/Yazi may need a newer release or community repo |
| Alpine | Alpine Linux | `apk` | ⚠️ Best effort; enable the community repo and install `bash` first |
| Aeryn OS | Aeryn OS | `moss` | ⚠️ Best effort; package names are still evolving |
| Gentoo | Gentoo | `emerge` | ⚠️ Best effort; Hyprland is in the GURU overlay |

The installer always continues with the configs even when a package cannot be resolved. It prints a clear list of what needs manual attention and the distro-specific next step. See [docs/DISTROS.md](docs/DISTROS.md) for details.

## Quick start

```sh
git clone https://github.com/mochiimoto/dotfles.git ~/dotfles
cd ~/dotfles
./setup.sh
```

That is the whole flow. The installer shows a plan first, asks once before making changes, and never starts Hyprland or any long-running process.

Want to preview without touching anything?

```sh
./setup.sh --dry-run
```

Fully unattended defaults (this never changes your login shell; add `--shell` if you want that too):

```sh
./setup.sh --yes
```

## What the installer does

1. Detects your distribution and package manager.
2. Installs the package groups that the configs expect (skip with `--no-packages`).
3. Copies `.config/*` into `~/.config/` and backs up existing component folders first.
4. Installs wallpapers into `~/Pictures/Wallpapers/dotfles/` and the optional set into `optional/`, and offers to download JetBrainsMono Nerd Font from the official Nerd Fonts release if it is missing.
5. Copies helper commands into `~/.local/bin/` and runs `chmod +x` on scripts.
6. Copies the guides into `~/.local/share/dotfles/docs/`.
7. Asks for your keyboard layout, terminal, welcome-screen preference, and optional monitor setup, then writes `~/.config/hypr/user.lua`.
8. Offers to change your login shell to fish (interactive runs only, or `--shell`).
9. Writes a timestamped `changes.txt` and install log so you can see exactly what happened.

### Installer options

```sh
./setup.sh                 # guided install
./setup.sh -y              # unattended defaults
./setup.sh --dry-run       # show the plan only
./setup.sh --no-packages   # configs only
./setup.sh --no-config     # packages only
./setup.sh --no-shell      # leave the login shell alone
./setup.sh -y --shell      # unattended, and also switch the login shell to fish
./setup.sh --help          # all options
```

Add extra packages with an environment variable:

```sh
DOTFLES_EXTRA_PACKAGES="firefox discord" ./setup.sh
```

## First login

Log out and choose **Hyprland** in your display manager. On first login you get a welcome window with:

- the keybind cheat sheet,
- the post-install checklist,
- a reminder that `~/.config/hypr/user.lua` is yours to edit.

Open it again any time with `SUPER + SHIFT + W`, or run:

```sh
dotfles-welcome
```

Check your setup with:

```sh
dotfles-doctor
```

## Keybinds

| Keybind | Action |
|---|---|
| `SUPER + Return` | Terminal (kitty) |
| `SUPER + Space` | Launcher (fuzzel) |
| `SUPER + E` | File manager (yazi) |
| `SUPER + Q` | Close window |
| `SUPER + F` | Fullscreen |
| `SUPER + V` | Toggle floating |
| `SUPER + S` | Scratchpad |
| `SUPER + L` | Lock screen |
| `SUPER + 1..0` | Switch workspace |
| `SUPER + SHIFT + 1..0` | Move window to workspace |
| `SUPER + Arrows` | Focus window |
| `SUPER + Drag` | Move or resize with the mouse |
| `SUPER + SHIFT + S` | Screenshot a region |
| `SUPER + SHIFT + R` | Reload Hyprland |
| `SUPER + SHIFT + W` | Welcome / keybind cheat sheet |
| `SUPER + SHIFT + D` | Run `dotfles-doctor` |
| `ALT + [` / `ALT + ]` | Volume down / up |
| `ALT + M` | Mute |

Full list: [docs/KEYBINDS.md](docs/KEYBINDS.md).

## Make it yours

Everything personal lives in one file:

`~/.config/hypr/user.lua`

```lua
return {
    terminal = "kitty",
    keyboard = { layout = "us" },

    monitors = {
        { output = "DP-1",     mode = "1920x1080@240", position = "0x0",    scale = 1 },
        { output = "HDMI-A-1", mode = "1920x1080@144", position = "1920x0", scale = 1 },
    },

    welcome = true,
    custom_binds = {
        { mods = "SUPER", key = "B", command = "firefox" },
    },
}
```

- Re-running `./setup.sh` preserves this file.
- The repo's default is in `.config/hypr/user.lua.example`.
- Find monitor names with `hyprctl monitors all`.
- Full guide: [docs/CUSTOMIZATION.md](docs/CUSTOMIZATION.md).

## Repository layout

| Path | Purpose |
|---|---|
| `.config/` | Hyprland, Fish, Kitty, Waybar, Fastfetch, Fuzzel, Yazi, GTK, Neovim |
| `assets/` | README banner and project art |
| `docs/` | Installation, post-install, keybinds, distro, customization, and troubleshooting guides |
| `lib/` | Modular installer: UI, detection, packages, config copying |
| `scripts/` | Helpers installed to `~/.local/bin` (`dotfles-welcome`, `dotfles-doctor`, `dotfles-session`, wallpaper cycle) |
| `wallpapers/` | Default wallpaper rotation |
| `OptionalWallpapers/` | Extra wallpapers installed into `optional/` (also part of the rotation) |
| `fonts/` | Font notes (no font binaries are bundled) |
| `setup.sh` | The installer |
| `install.sh` | Alias for `setup.sh` |

## Backups and rollback

Every run creates:

```text
~/.local/state/dotfles/
├── backups/
│   └── 20261203-131500/
│       ├── changes.txt          # added / overwritten / preserved / backed up
│       └── .config/...          # your previous component folders
├── logs/
│   └── install-20261203-131500.log
└── latest -> backups/20261203-131500
```

The easiest way to roll back one component:

```sh
mkdir -p ~/.config/hypr
cp -a ~/.local/state/dotfles/latest/.config/hypr/. ~/.config/hypr/
```

Review what changed:

```sh
cat ~/.local/state/dotfles/latest/changes.txt
```

## Documentation

| Guide | What it covers |
|---|---|
| [Installation](docs/INSTALLATION.md) | Full install walkthrough, flags, and modes |
| [Post-install](docs/POST_INSTALL.md) | First login, monitors, fonts, wallpapers, shell |
| [Keybinds](docs/KEYBINDS.md) | Complete keybind reference |
| [Customization](docs/CUSTOMIZATION.md) | `user.lua`, Waybar, Kitty, Fish, welcome screen |
| [Distributions](docs/DISTROS.md) | Per-distro notes and package availability |
| [Dependencies](docs/DEPENDENCIES.md) | Package groups and optional tools |
| [Troubleshooting](docs/TROUBLESHOOTING.md) | Common fixes and restore steps |
| [Changelog](CHANGELOG.md) | What changed in this release |

## Safety notes

- This is a personal desktop setup, not a universal installer. Read the plan before confirming.
- The installer never deletes unrelated files from `~/.config`.
- Backups are created before merges, but keeping your own independent backup is still sensible.
- Hyprland configs only work on **Hyprland 0.57+** (Lua config). Older versions used `hyprland.conf`.
- No Hyprland, Waybar, wallpaper loop, or notification daemon is started by the installer.

## Credits

Made and maintained by **Mochii**. Inspired by [Zeibytes' public Linux rice](https://github.com/Zeibytes/most-racist-rice-V2). LazyVim, Kitty, Hyprland, Waybar, Fish, Fastfetch, Fuzzel, Yazi, GTK, Neovim, and Nerd Fonts are separate upstream projects. See [CREDITS.md](CREDITS.md).
