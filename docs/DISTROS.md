# Distribution guide

The installer detects your **package manager**, not the distribution name. Derivatives that use the same manager generally work without extra code.

| Family | Package manager | Support level | Notes |
|---|---|---|---|
| Arch | `pacman` | Full | Best-supported path |
| Fedora | `dnf` | Full | Best-supported path |
| Immutable Fedora | `rpm-ostree` | Good | Packages are layered; reboot required |
| Debian / Ubuntu | `apt` | Partial | Hyprland and Yazi may need a newer release or community repo |
| Alpine | `apk` | Best effort | Enable community/testing repositories; install `bash` first |
| Aeryn OS | `moss` | Best effort | Package names are still evolving |
| Gentoo | `emerge` | Best effort | Hyprland lives in the GURU overlay |

The configs are always installed, even when a package cannot be resolved. The installer prints the missing names and a distro-specific hint.

## Arch family

Examples: Arch Linux, Artix, EndeavourOS, CachyOS, Garuda.

```sh
sudo pacman -Syu
git clone https://github.com/mochiimoto/dotfles.git ~/dotfles
cd ~/dotfles
./setup.sh
```

Requirements:

- `[extra]` repository enabled (default on Arch).
- `base-devel` is not needed for this install, but AUR helpers such as `yay` or `paru` are useful for optional tools.
- `awww` may need an AUR helper. The package set includes `swaybg`, which the wallpaper cycle uses automatically when `awww`/`swww` are missing.
- **Artix / non-systemd:** supported. `dotfles-session` (in the default autostart) starts `pipewire`, `wireplumber`, `pipewire-pulse` and a polkit agent when systemd is not running. Your OpenRC/runit/s6 service for NetworkManager and elogind is still your own to enable.

## Fedora family

Examples: Fedora Workstation, Fedora KDE, Nobara.

```sh
sudo dnf upgrade --refresh
git clone https://github.com/mochiimoto/dotfles.git ~/dotfles
cd ~/dotfles
./setup.sh
```

Notes:

- `dnf` and `rpm-ostree` are both handled.
- On immutable editions (Silverblue, Kinoite, Bazzite), packages are layered. Reboot after the first run before logging into Hyprland.
- Some optional tools may live in RPM Fusion; the base desktop set does not require it.
- `jetbrains-mono-fonts-all` is plain JetBrains Mono; the installer offers to download the Nerd Font variant.

## Debian and Ubuntu family

Examples: Debian, Ubuntu, Pop!_OS, Linux Mint, Kali.

```sh
sudo apt-get update
git clone https://github.com/mochiimoto/dotfles.git ~/dotfles
cd ~/dotfles
./setup.sh
```

Notes:

- Stable Debian and older Ubuntu releases may not ship `hyprland`, `yazi`, `waybar`, or `fuzzel`.
- The installer reports those as missing and still installs the configs.
- `fonts-jetbrains-mono` is plain JetBrains Mono; the installer offers to download the Nerd Font variant.
- For a complete desktop, use a newer release or a community repository that provides Hyprland. Read that repository's instructions before adding it.

Useful check after adding a community repo:

```sh
apt-cache policy hyprland waybar yazi fuzzel
```

## Alpine Linux

```sh
doas apk add bash
doas apk update
git clone https://github.com/mochiimoto/dotfles.git ~/dotfles
cd ~/dotfles
./setup.sh
```

Notes:

- Enable the `community` repository in `/etc/apk/repositories`.
- Some Wayland packages live in `testing`; enable it only if you understand the tradeoff.
- Alpine uses `elogind` rather than systemd. The package group uses `polkit-elogind`.
- `doas` is standard on Alpine; the installer and Fish helpers support it.

## Aeryn OS

```sh
sudo moss sync -u
git clone https://github.com/mochiimoto/dotfles.git ~/dotfles
cd ~/dotfles
./setup.sh
```

Notes:

- Moss is a newer package manager and its command names have changed over time. The installer tries `moss package add` first, then falls back to `moss install`.
- Search for current names with:

```sh
moss search <name>
```

- If a package is not found, the installer lists it and continues. Install the closest equivalent, then run:

```sh
./setup.sh --no-config
```

## Gentoo

```sh
sudo eselect repository enable guru
sudo emerge --sync
git clone https://github.com/mochiimoto/dotfles.git ~/dotfles
cd ~/dotfles
./setup.sh
```

Notes:

- Hyprland is in the **GURU** overlay.
- The package group uses Portage atoms (`category/package`). Use flags and keywords may need tuning:

```sh
sudo emerge --ask gui-wm/hyprland
```

- If `emerge` refuses a package because of keywords, add the needed entries to `/etc/portage/package.accept_keywords` according to the package's documentation.
- The installer runs `emerge --ask=n --noreplace --quiet` and then reports anything unresolved.

## NixOS and other immutable systems

There is no NixOS package map. The configs can still be copied:

```sh
./setup.sh --no-packages --no-shell
```

Then add the packages through `configuration.nix` or Home Manager. Keep `~/.config/hypr/user.lua` in your Nix configuration if you manage dotfiles declaratively.

## No supported package manager

If detection fails, the installer skips packages and installs the configs:

```sh
./setup.sh --no-packages
```

Install the dependencies from [DEPENDENCIES.md](DEPENDENCIES.md) with whatever tool your system provides, then verify with:

```sh
dotfles-doctor
```
