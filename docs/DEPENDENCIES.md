# Dependencies

The installer chooses a package group for the detected package manager. Package names differ between distributions, so a group can partially fail; the installer then retries each package individually and reports what is missing.

## Core tools

| Package | Used for |
|---|---|
| Fish | Interactive shell and Hyprland TTY autostart |
| Kitty | Terminal emulator |
| Neovim | Text editor |
| Waybar | Status bar |
| Fastfetch | System information |
| Fuzzel | Application launcher |
| Yazi | Terminal file manager |
| GTK 3 / GTK 4 | Toolkit settings |
| zoxide | Fish directory navigation |
| bc | Waybar animation timing |
| fontconfig | Font discovery and cache |
| tree | Fish `ls`/`ll` aliases (falls back to `ls`) |
| ripgrep, fd | Neovim/LazyVim search and file picking |
| git, curl | Plugin and tool installation |

## Hyprland desktop

| Package | Used for |
|---|---|
| Hyprland | Wayland compositor |
| Hyprlock | Screen locker |
| grim, slurp | Screenshots and region selection |
| wl-clipboard | Clipboard |
| mako | Notifications |
| playerctl | Media keys |
| wireplumber, pipewire | Audio |
| pavucontrol | Volume GUI |
| brightnessctl | Brightness keys |
| swaybg | Wallpaper backend (used when `awww`/`swww` are absent) |
| network-manager-applet | Network tray (started by `dotfles-session`) |
| xdg-desktop-portal-hyprland | Screen sharing and portals |
| hyprpolkitagent | Polkit authentication agent (started by `dotfles-session`) |
| qt5-wayland, qt6-wayland | Qt application support |

`awww` or `swww` is optional and used by the wallpaper cycle. It is not part of the default package group because it is not packaged consistently across distributions. If neither is installed, the wallpaper cycle uses `swaybg`, which is in the default package group.

## Fonts

The configs use **JetBrainsMono Nerd Font**.

| Distribution | Package |
|---|---|
| Arch | `ttf-jetbrains-mono-nerd` |
| Fedora | `jetbrains-mono-fonts-all` (plain JetBrains Mono; the installer offers the Nerd Font download) |
| Debian/Ubuntu | `fonts-jetbrains-mono` (plain JetBrains Mono; the installer offers the Nerd Font download) |
| Alpine | `font-jetbrains-mono-nerd` |
| Gentoo | `media-fonts/jetbrains-mono` (plain; the installer offers the Nerd Font download) |
| Aeryn OS | search `jetbrains-mono` |

Verify:

```sh
fc-match "JetBrainsMono Nerd Font"
```

If the output is not JetBrains, Nerd Font glyphs will render as boxes. See [POST_INSTALL.md](POST_INSTALL.md).

## Optional tools

- **lazygit** — Git TUI used by LazyVim.
- **unzip** — archive support.
- **nodejs / npm** — language servers and some Neovim plugins.
- **python-pynvim** — Python provider for Neovim.
- **btop** — referenced as an example keybind only; install it if you add that bind.
- **Waycat / Skulltype fonts** — only needed for the optional animated Waybar modules. Not bundled.

## Ways to install missing pieces

Use your package manager directly, or the Fish helpers:

```fish
pkg-install <package>
search <term>
```

Then apply the configs without reinstalling packages:

```sh
cd ~/dotfles
./setup.sh --no-packages
```

Or add extra packages during the install:

```sh
DOTFLES_EXTRA_PACKAGES="firefox discord" ./setup.sh
```

## Distribution notes

See [DISTROS.md](DISTROS.md) for per-distro commands, repository requirements, and known gaps.
