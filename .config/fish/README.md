# Fish

This directory contains the interactive Fish shell configuration.

## File

- `config.fish` — prompt, Tokyo Night syntax colors, package helpers, aliases, key bindings, optional integrations, and PATH additions.

## Package helpers

The configuration defines functions that detect your package manager:

```fish
update              # update the system
pkg-install <package>   # install packages (named so coreutils `install` still works)
remove <package>    # remove packages
search <term>       # search packages
clean               # clean the package cache
```

Supported managers: `pacman`, `rpm-ostree`, `dnf`, `apt`, `apk`, `emerge`, and `moss`.

The privilege helper uses `doas` when available and falls back to `sudo`. Nothing is hardcoded to one distro.

## Requirements

Install Fish. The configuration initializes `zoxide` when it is available. `ls` and `ll` show a tree when present and called without flags; `ls -lh` and friends run the real `ls`.

## Apply changes

Open a new Fish session, or run:

```fish
source ~/.config/fish/config.fish
```

## Login shell

The installer offers to change your login shell to fish (never during `--yes` unless you add `--shell`). To do it manually:

```sh
chsh -s "$(command -v fish)"
```

## TTY autostart

When Fish starts on `/dev/tty1` outside Wayland, it execs `start-hyprland` or `Hyprland` if either is available.
