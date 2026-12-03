#!/usr/bin/env bash
# Small, dependency-free terminal UI helpers for the dotfles installer.

if [[ -t 1 || -t 2 ]] && [[ -z "${NO_COLOR:-}" ]]; then
  C_RESET=$'\033[0m'
  C_BOLD=$'\033[1m'
  C_DIM=$'\033[2m'
  C_BLUE=$'\033[38;5;75m'
  C_PURPLE=$'\033[38;5;141m'
  C_CYAN=$'\033[38;5;116m'
  C_GREEN=$'\033[38;5;114m'
  C_YELLOW=$'\033[38;5;179m'
  C_RED=$'\033[38;5;203m'
  C_GRAY=$'\033[38;5;243m'
  C_WHITE=$'\033[38;5;255m'
else
  C_RESET='' C_BOLD='' C_DIM='' C_BLUE='' C_PURPLE='' C_CYAN=''
  C_GREEN='' C_YELLOW='' C_RED='' C_GRAY='' C_WHITE=''
fi

ui_banner() {
  printf '\n'
  printf '%s\n' "${C_PURPLE}  ██████╗  ██████╗ ████████╗███████╗██╗     ███████╗███████╗${C_RESET}"
  printf '%s\n' "${C_PURPLE}  ██╔══██╗██╔═══██╗╚══██╔══╝██╔════╝██║     ██╔════╝██╔════╝${C_RESET}"
  printf '%s\n' "${C_BLUE}  ██║  ██║██║   ██║   ██║   █████╗  ██║     █████╗  ███████╗${C_RESET}"
  printf '%s\n' "${C_BLUE}  ██║  ██║██║   ██║   ██║   ██╔══╝  ██║     ██╔══╝  ╚════██║${C_RESET}"
  printf '%s\n' "${C_CYAN}  ██████╔╝╚██████╔╝   ██║   ██║     ███████╗███████╗███████║${C_RESET}"
  printf '%s\n' "${C_CYAN}  ╚═════╝  ╚═════╝    ╚═╝   ╚═╝     ╚══════╝╚══════╝╚══════╝${C_RESET}"
  printf '  %sMochii // Hyprland • Fish • Kitty • Waybar • Neovim • Yazi%s\n' "${C_GRAY}" "${C_RESET}"
  printf '\n'
}

ui_title() {
  printf '\n%s%s%s\n' "${C_PURPLE}${C_BOLD}" "$*" "${C_RESET}"
}

ui_section() {
  printf '\n%s── %s %s%s\n' "${C_PURPLE}" "$*" "${C_GRAY}" "$(printf '─%.0s' {1..48})${C_RESET}"
}

ui_rule() {
  printf '%s%s%s\n' "${C_GRAY}" "$(printf '─%.0s' {1..64})" "${C_RESET}"
}

ui_kv() {
  printf '  %s%-22s%s %s\n' "${C_GRAY}" "${1:-}" "${C_RESET}" "${2:-}"
}

ui_info() {
  printf '  %s•%s %s\n' "${C_BLUE}" "${C_RESET}" "$*"
}

ui_ok() {
  printf '  %s✔%s %s\n' "${C_GREEN}" "${C_RESET}" "$*"
}

ui_warn() {
  printf '  %s!%s %s\n' "${C_YELLOW}" "${C_RESET}" "$*" >&2
}

ui_err() {
  printf '  %s✖%s %s\n' "${C_RED}" "${C_RESET}" "$*" >&2
}

ui_note() {
  printf '  %s→%s %s\n' "${C_CYAN}" "${C_RESET}" "$*"
}

ui_item() {
  printf '  %s%s%s\n' "${C_DIM}" "$*" "${C_RESET}"
}
