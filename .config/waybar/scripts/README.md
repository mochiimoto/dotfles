# Waybar helper scripts

These scripts provide optional animated text frames for Waybar custom modules.

- `catloop.sh` — animated cat frames whose cadence responds to CPU activity.
- `skull.sh` — alternate animated frame sequence.
- `run-catloop.sh` — resolves its own directory and launches `catloop.sh`.
- Styling for `#custom-cpucat` and `#custom-skull` lives in `../style.css`.

The animation scripts are launched by Waybar and run continuously while their module is active. They are not installation scripts. They require Bash, `awk`, `bc`, and a Waybar font that contains the selected glyphs.

The animation concept was inspired in part by the GNOME RunCat project: https://github.com/win0err/gnome-runcat. This repository's scripts and integration have been adapted for this Waybar setup. Retain relevant upstream notices when modifying or redistributing third-party material.
