# Changelog

## 2.0.1 - 2026-12-03

Branding pass (Mochii // dotfles) plus fixes from a full audit.

### Installer

- Fixed the installer version being overwritten by `VERSION` from `/etc/os-release` (it printed e.g. "dotfles installer 24.04.5 LTS" on Ubuntu). os-release is now read in subshells.
- `--yes` and non-interactive runs no longer change your login shell. New `--shell` flag opts in.
- `user.lua` is no longer shipped; it is created once from `user.lua.example` and never overwritten. It is gitignored.
- Component folders are only backed up when something in them actually changes (re-runs no longer copy everything every time).
- Offers to download JetBrainsMono Nerd Font from the official Nerd Fonts release when it is missing (distro `jetbrains-mono` packages are not Nerd Fonts).
- Fixed `&` in answers being mangled when `user.lua` is generated (bash 5.2+).
- Fixed wrong package names: Alpine `gtk4.0`, Gentoo `gui-libs/gtk:4`; removed an unverified Gentoo font atom.

### Session and scripts

- New `dotfles-session`: starts a polkit agent, nm-applet, and PipeWire/WirePlumber/pipewire-pulse on non-systemd systems (Artix/OpenRC). Added to the default autostart.
- `velocity-wallpaper-cycle` now falls back to `swaybg` when `awww`/`swww` are missing, so the default install shows a wallpaper. The rotation includes `optional/`. `DOTFLES_WALLPAPERS` is accepted (`DOTFILES_WALLPAPERS` still works).
- `dotfles-doctor`: real install hints per package manager (was a literal `install <package>`), working `~` paths, no more shadowing `head`, new checks for polkit agent, PipeWire/WirePlumber, waybar and mako.
- `dotfles-welcome`: the "seen" marker is only written after the window actually opened.
- Waybar animation scripts: quoted output, `read -r`, no `eval`; removed the stale `scripts/config` and unused `scripts/style.css`.

### Config

- Fish: the package installer helper is now `pkg-install` so coreutils `install` is not shadowed; `ls`/`ll` run the real `ls` when you pass flags; removed a leftover `.spicetify` PATH entry.
- Yazi: `theme.toml` and `keymap.toml` now use `mgr` like `yazi.toml` (needs yazi 25.5 or newer).
- Kitty: fixed a stale theme comment and a stray indented option.
- Neovim dashboard header and installer banner now read dotfles / Mochii.
- Removed the duplicate `OptionalWallpapers/hllwnight.png` and the unused `fastfetch/fedora.txt`.

### Docs

- README, CREDITS, installer, welcome screen, and doctor are branded "Mochii // dotfles".
- Docs corrected for font packages, the swaybg fallback, `--yes`/`--shell`, Artix/OpenRC, and `user.lua` handling.

## 2.0.0 — 2026-12-03

A full installer and configuration overhaul focused on a clean first install on more distributions.

### Installer

- Rewrote `setup.sh` into a modular installer under `lib/` (`ui.sh`, `common.sh`, `detect.sh`, `packages.sh`, `configs.sh`).
- Added package maps for Arch (`pacman`), Fedora (`dnf` and `rpm-ostree`), Debian/Ubuntu (`apt`), Alpine (`apk`), Aeryn OS (`moss`), and Gentoo (`emerge`).
- Added a plan screen, `--dry-run`, `--yes`, `--no-packages`, `--no-config`, `--no-assets`, `--no-scripts`, `--no-shell`, `--no-customize`, `--verbose`, `--version`, and `--help`.
- Existing config component folders are backed up to `~/.local/state/dotfles/backups/<timestamp>/` before merging.
- Every run writes `changes.txt` with added, overwritten, unchanged, preserved, and backed-up entries.
- Install logs are written to `~/.local/state/dotfles/logs/`.
- Helper scripts are installed to `~/.local/bin/` and made executable automatically.
- Required directories are created during install.
- Offers to change the login shell to fish and updates `/etc/shells` when needed.
- Individual package retry after a failed group, with a missing-package report and distro-specific guidance.
- Refuses to run as root; asks for privileges only when needed.
- `DOTFLES_EXTRA_PACKAGES` environment variable for adding packages.

### Hyprland

- Migrated to the native Hyprland 0.57+ Lua configuration.
- Added `~/.config/hypr/user.lua` for monitors, keyboard, cursor, touchpad, programs, autostart, welcome toggle, and custom keybinds.
- The installer preserves an existing `user.lua` on later runs.
- Added automatic monitor placement when no monitors are listed.
- Added a first-login welcome window and a keybind cheat sheet.
- Added `SUPER + SHIFT + W` (welcome) and `SUPER + SHIFT + D` (`dotfles-doctor`).
- Added `SUPER + ALT + H/J/K/L` focus aliases to avoid the `SUPER + L` lock conflict.
- Added cross-desktop environment variables for Qt, GTK, Electron, Firefox, and portals.
- Added layer blur rules, window rules, and wider media/brightness key support.
- Added a defensive `pcall(require, "user")` fallback.

### Shell and terminal

- Fish package helpers now detect `pacman`, `dnf`, `apt`, `apk`, `emerge`, or `moss`.
- Privilege helper uses `doas` when available and falls back to `sudo`.
- Added `update`, `install`, `remove`, `search`, and `clean` functions.
- `ls`/`ll` fall back to `ls` when `tree` is missing.
- Added `~/.local/bin` to PATH.
- Fish autostarts Hyprland from `/dev/tty1` when available.
- Kitty now uses the Tokyo Night theme and `JetBrainsMono Nerd Font`.

### Desktop components

- Waybar: replaced the hardcoded `hyprland/workspaces` layout, removed `clst/` and machine-specific references, added `custom/dotfles`, `mpris`, volume, CPU, memory, disk, network, clock, and tray modules.
- Added a Tokyo Night `mako` notification config.
- Updated Waybar styles to match the new module IDs.
- Fastfetch is now distro-neutral and reads hardware from the running system.
- Added a Tokyo Night Fuzzel config.
- Fixed Yazi keymap and theme typos.
- Added GTK 3 and GTK 4 settings.
- Hyprlock now uses the installed wallpaper path and a dotfles wordmark.

### Scripts

- Added `dotfles-welcome` — first-login cheat sheet and post-install checklist.
- Added `dotfles-doctor` — checks commands, fonts, scripts, wallpapers, docs, and shell.
- Reworked `velocity-wallpaper-cycle` for `awww`/`swww`, `DOTFILES_WALLPAPERS`, and a cache path.
- Wallpaper cycle no longer loops tightly on an empty directory.

### Documentation

- Rewrote the README with a banner, supported-distro table, quick start, installer behavior, keybind overview, customization, backup/rollback, and documentation links.
- Added `docs/POST_INSTALL.md`, `docs/KEYBINDS.md`, `docs/DISTROS.md`, `docs/TROUBLESHOOTING.md`, and this changelog.
- Rewrote `docs/INSTALLATION.md`, `docs/DEPENDENCIES.md`, and `docs/CUSTOMIZATION.md`.
- Added `assets/banner.png` for the README hero image.

### Fixes

- Corrected the repository clone URL to `mochiimoto/dotfles`.
- Fixed Yazi's `manger` keymap typo and theme option typos.
- Removed hardcoded `doas pacman` aliases.
- Removed Arch-specific Waybar and Fastfetch assumptions.
- Updated `install.sh` to remain a thin alias for `setup.sh`.
