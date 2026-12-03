#!/usr/bin/env bash
# =========================================================
# Mochii // dotfles // installer
# =========================================================
set -Eeuo pipefail

ROOT="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="${HOME:?HOME is not set}"
DOTFLES_VERSION="2.0.1"

NO_PACKAGES=0
NO_CONFIG=0
NO_ASSETS=0
NO_SCRIPTS=0
NO_SHELL=0
NO_CUSTOMIZE=0
FORCE_SHELL=0
ASSUME_YES=0
DRY_RUN=0
VERBOSE=0

# shellcheck source=lib/ui.sh
source "$ROOT/lib/ui.sh"
# shellcheck source=lib/common.sh
source "$ROOT/lib/common.sh"
# shellcheck source=lib/detect.sh
source "$ROOT/lib/detect.sh"
# shellcheck source=lib/packages.sh
source "$ROOT/lib/packages.sh"
# shellcheck source=lib/configs.sh
source "$ROOT/lib/configs.sh"

usage() {
  cat <<'EOF'
Mochii // dotfles installer

Usage:
  ./setup.sh [options]

Options:
  -y, --yes            Accept defaults and skip the confirmation prompt.
                       (Does not change your login shell; add --shell for that.)
      --no-packages    Do not install system packages.
      --no-config      Do not copy configs, wallpapers, fonts, or docs.
      --no-assets      Install configs but skip wallpapers and fonts.
      --no-scripts     Install configs but skip helper scripts.
      --no-shell       Do not offer to change your login shell to fish.
      --shell          Change the login shell to fish without asking (for -y runs).
      --no-customize   Do not ask about keyboard, terminal, or monitors.
      --dry-run        Show the plan and exit without changing anything.
  -v, --verbose        Print extra command output.
  -h, --help           Show this help.
      --version        Show the installer version.

Examples:
  ./setup.sh                     # guided install
  ./setup.sh -y                  # unattended defaults
  ./setup.sh --dry-run           # preview only
  ./setup.sh --no-packages       # configs only
  DOTFLES_EXTRA_PACKAGES="firefox" ./setup.sh

Backups:
  ~/.local/state/dotfles/backups/<timestamp>/
  The timestamped folder contains the previous configs and changes.txt.
EOF
}

for arg in "$@"; do
  case "$arg" in
    -y|--yes) ASSUME_YES=1 ;;
    --no-packages) NO_PACKAGES=1 ;;
    --no-config) NO_CONFIG=1 ;;
    --no-assets) NO_ASSETS=1 ;;
    --no-scripts) NO_SCRIPTS=1 ;;
    --no-shell) NO_SHELL=1 ;;
    --shell) FORCE_SHELL=1 ;;
    --no-customize) NO_CUSTOMIZE=1 ;;
    --dry-run) DRY_RUN=1 ;;
    -v|--verbose) VERBOSE=1 ;;
    -h|--help) usage; exit 0 ;;
    --version) printf 'dotfles installer %s\n' "$DOTFLES_VERSION"; exit 0 ;;
    *) ui_err "Unknown option: $arg"; printf '\n'; usage >&2; exit 2 ;;
  esac
done

if [[ ! -d "$ROOT/.config" ]]; then
  die "The repository's .config directory was not found. Run setup.sh from the repository root."
fi

if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
  if [[ -n "${SUDO_USER:-}" ]]; then
    die "Run this installer as ${SUDO_USER}, not with sudo. It asks for privileges only when needed."
  fi
  die "Run this installer as your normal user, not as root."
fi

if ((VERBOSE)); then
  set -x
fi

trap 'code=$?; ui_err "Installer stopped at line $LINENO (exit $code)."; [[ -n "${LOG_FILE:-}" ]] && ui_note "Log: $LOG_FILE"; exit $code' ERR

detect_distro
detect_pm
select_packages

CONFIG_DIRS=()
while IFS= read -r -d '' item; do
  CONFIG_DIRS+=("$(basename "$item")")
done < <(find "$ROOT/.config" -mindepth 1 -maxdepth 1 -type d -print0 | sort -z)

WALLPAPER_COUNT=0
if [[ -d "$ROOT/wallpapers" ]]; then
  WALLPAPER_COUNT="$(find "$ROOT/wallpapers" -maxdepth 1 -type f | wc -l | tr -d ' ')"
fi

FONT_COUNT=0
if [[ -d "$ROOT/fonts" ]]; then
  FONT_COUNT="$(find "$ROOT/fonts" -type f \( -iname '*.ttf' -o -iname '*.otf' -o -iname '*.woff' -o -iname '*.woff2' \) | wc -l | tr -d ' ')"
fi

show_pkg_group() {
  local label="${1:-}"
  shift || true
  (($#)) || return 0
  printf '  %s%-18s%s %s\n' "${C_GRAY}" "$label" "${C_RESET}" "$*"
}

ui_banner
ui_title "Mochii // dotfles installer ${DOTFLES_VERSION}"
ui_kv "Distribution" "$DISTRO_NAME"
ui_kv "Package manager" "$PM_LABEL"
ui_kv "Target user" "$(id -un)"
ui_kv "Repository" "$ROOT"

ui_section "Install plan"

if ((NO_PACKAGES)); then
  ui_info "Packages: skipped (--no-packages)"
elif [[ -n "${PM:-}" ]]; then
  printf '  %sPackages via %s%s\n' "${C_BOLD}" "$PM_LABEL" "${C_RESET}"
  show_pkg_group "Core tools" "${PKG_BASE[@]}"
  show_pkg_group "Hyprland desktop" "${PKG_DESKTOP[@]}"
  show_pkg_group "Fonts" "${PKG_FONTS[@]}"
  show_pkg_group "Optional extras" "${PKG_OPTIONAL[@]}"
else
  ui_warn "No supported package manager detected; package installation will be skipped."
fi

if ((NO_CONFIG)); then
  ui_info "Files: skipped (--no-config)"
else
  ui_info "Configs: ${CONFIG_DIRS[*]}"
  ui_info "Destination: ~/.config/ (existing dirs are backed up first)"
  if ((NO_ASSETS)); then
    ui_info "Wallpapers/fonts: skipped (--no-assets)"
  else
    ui_info "Wallpapers: ${WALLPAPER_COUNT} main file(s) + optional set -> ~/Pictures/Wallpapers/dotfles/"
    if ((FONT_COUNT > 0)); then
      ui_info "Fonts: ${FONT_COUNT} bundled file(s) -> ~/.local/share/fonts/dotfles/"
    else
      ui_info "Fonts: JetBrainsMono Nerd Font (distro package, or an offered download from the official Nerd Fonts release)"
    fi
  fi
  if ((NO_SCRIPTS)); then
    ui_info "Helper scripts: skipped (--no-scripts)"
  else
    ui_info "Helper scripts: ~/.local/bin (auto chmod +x)"
  fi
  ui_info "Local docs: ~/.local/share/dotfles/docs"
  ui_info "Personal overrides: ~/.config/hypr/user.lua (created once from user.lua.example, then never overwritten)"
fi

if ((NO_SHELL)); then
  ui_info "Login shell: unchanged (--no-shell)"
else
  if ((FORCE_SHELL)); then
    ui_info "Login shell: change to fish (--shell)"
  elif ((ASSUME_YES)); then
    ui_info "Login shell: unchanged (--yes never changes it; add --shell to opt in)"
  else
    ui_info "Login shell: change to fish (you are asked first)"
  fi
fi

ui_section "Safety"
ui_info "Existing ~/.config components are copied to a timestamped backup."
ui_info "Unrelated files in ~/.config are left alone."
ui_info "A changes.txt file lists every added, overwritten, and preserved file."
ui_info "No Hyprland, Waybar, or wallpaper process is started by the installer."
ui_info "Use --dry-run to preview without touching anything."

if ((DRY_RUN)); then
  printf '\n'
  ui_ok "Dry run complete. No changes were made."
  printf '\n'
  exit 0
fi

if ! confirm "Proceed with the installation?" y; then
  printf '\n'
  ui_info "Cancelled. No changes were made."
  exit 0
fi

init_state
log_event "installer $DOTFLES_VERSION started"
log_event "distro $DISTRO_NAME / pm $PM_LABEL"

install_packages
install_configs
install_assets
install_scripts
install_docs
configure_user
change_shell

log_event "installer finished"
print_summary
