#!/usr/bin/env bash
# Shared helpers for the dotfles installer.

have() {
  command -v "${1:-}" >/dev/null 2>&1
}

die() {
  ui_err "${*:-Unknown error}"
  exit 1
}

# Run a command with root privileges, preferring whatever the system provides.
run_priv() {
  if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
    "$@"
  elif have sudo; then
    sudo "$@"
  elif have doas; then
    doas "$@"
  else
    die "Root privileges are required, but neither sudo nor doas is installed."
  fi
}

timestamp() {
  date +%Y%m%d-%H%M%S
}

# Interactive yes/no prompt. In --yes mode it returns success immediately.
confirm() {
  local prompt="${1:-Proceed?}"
  local default="${2:-y}"
  local answer=""

  if [[ "${ASSUME_YES:-0}" -eq 1 ]]; then
    return 0
  fi

  if [[ "$default" == "y" ]]; then
    prompt="$prompt [Y/n] "
  else
    prompt="$prompt [y/N] "
  fi

  # No terminal: fall back to the default instead of hanging.
  if [[ ! -t 0 ]]; then
    [[ "$default" == "y" ]]
    return
  fi

  read -r -p "$prompt" answer || answer=""
  answer="${answer:-$default}"

  [[ "$answer" =~ ^[Yy]([Ee][Ss])?$ ]]
}

# Ask for a value with a default. Empty input keeps the default.
ask() {
  local prompt="${1:-Value}"
  local default="${2:-}"
  local answer=""

  if [[ ! -t 0 ]]; then
    printf '%s' "$default"
    return
  fi

  if [[ -n "$default" ]]; then
    read -r -p "$prompt [$default]: " answer || answer=""
  else
    read -r -p "$prompt: " answer || answer=""
  fi

  printf '%s' "${answer:-$default}"
}

log_event() {
  [[ -n "${LOG_FILE:-}" ]] || return 0
  printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*" >>"$LOG_FILE" 2>/dev/null || true
}

record_change() {
  [[ -n "${CHANGES_FILE:-}" ]] || return 0
  printf '%s\n' "$*" >>"$CHANGES_FILE" 2>/dev/null || true
}

# Escape a value for use inside a Lua double-quoted string.
lua_escape() {
  local value="${1:-}"
  value="${value//\\/\\\\}"
  value="${value//\"/\\\"}"
  printf '%s' "$value"
}

dedupe_words() {
  local -A seen=()
  local word
  for word in "$@"; do
    [[ -n "$word" ]] || continue
    [[ -n "${seen[$word]:-}" ]] && continue
    seen[$word]=1
    printf '%s\n' "$word"
  done
}
