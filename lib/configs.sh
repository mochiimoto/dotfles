#!/usr/bin/env bash
# Mochii // dotfles: configuration, asset, script, and shell installation.

BACKED_UP_COUNT=0
ADDED_COUNT=0
OVERWRITTEN_COUNT=0
PRESERVED_COUNT=0
USER_LUA_PRESERVED=0

init_state() {
  STAMP="${DOTFLES_STAMP:-$(timestamp)}"
  STATE_ROOT="$HOME_DIR/.local/state/dotfles"
  BACKUP_ROOT="$STATE_ROOT/backups/$STAMP"
  LOG_DIR="$STATE_ROOT/logs"
  LOG_FILE="$LOG_DIR/install-$STAMP.log"
  CHANGES_FILE="$BACKUP_ROOT/changes.txt"

  mkdir -p \
    "$BACKUP_ROOT" \
    "$LOG_DIR" \
    "$HOME_DIR/.config" \
    "$HOME_DIR/.local/bin" \
    "$HOME_DIR/.local/share/dotfles" \
    "$HOME_DIR/.local/share/fonts/dotfles" \
    "$HOME_DIR/.cache/dotfles" \
    "$HOME_DIR/Pictures/Wallpapers/dotfles"

  : >"$CHANGES_FILE"
  {
    printf 'dotfles install — %s\n' "$(date '+%Y-%m-%d %H:%M:%S')"
    printf 'user: %s\n' "$(id -un 2>/dev/null || printf '%s' "$USER")"
    printf 'home: %s\n' "$HOME_DIR"
    printf 'distro: %s\n' "$DISTRO_NAME"
    printf 'package manager: %s\n' "$PM_LABEL"
    printf 'repo: %s\n' "$ROOT"
    printf '%s\n\n' "$(printf '%.0s-' {1..60})"
  } >>"$CHANGES_FILE"

  printf 'dotfles install log — %s\n\n' "$(date '+%Y-%m-%d %H:%M:%S')" >"$LOG_FILE"

  if [[ -L "$STATE_ROOT/latest" || ! -e "$STATE_ROOT/latest" ]]; then
    ln -sfn "$BACKUP_ROOT" "$STATE_ROOT/latest"
  fi
}

backup_path() {
  local path="${1:-}"
  local label="${2:-}"
  [[ -e "$path" || -L "$path" ]] || return 0

  local rel="${path#"$HOME_DIR"/}"
  mkdir -p "$BACKUP_ROOT/$(dirname "$rel")"
  cp -a "$path" "$BACKUP_ROOT/$rel"
  BACKED_UP_COUNT=$((BACKED_UP_COUNT + 1))
  record_change "backup      $rel${label:+ ($label)}"
  log_event "backup $rel"
}

copy_files_from() {
  local src="${1:-}"
  local dst="${2:-}"
  local skip_rel="${3:-}"
  local rel srcf dstf

  while IFS= read -r rel; do
    [[ -n "$rel" ]] || continue
    [[ -n "$skip_rel" && "$rel" == "$skip_rel" ]] && continue
    srcf="$src/$rel"
    dstf="$dst/$rel"

    if [[ -e "$dstf" || -L "$dstf" ]]; then
      if cmp -s "$srcf" "$dstf"; then
        record_change "unchanged   ${dstf#"$HOME_DIR"/}"
      else
        record_change "overwritten ${dstf#"$HOME_DIR"/}"
        OVERWRITTEN_COUNT=$((OVERWRITTEN_COUNT + 1))
      fi
    else
      record_change "added       ${dstf#"$HOME_DIR"/}"
      ADDED_COUNT=$((ADDED_COUNT + 1))
    fi

    mkdir -p "$(dirname "$dstf")"
    cp -a "$srcf" "$dstf"
  done < <(cd "$src" && find . \( -type f -o -type l \) | sed 's|^\./||')

  # Preserve intentionally empty directories too.
  while IFS= read -r rel; do
    [[ -n "$rel" && "$rel" != "." ]] || continue
    mkdir -p "$dst/$rel"
  done < <(cd "$src" && find . -type d | sed 's|^\./||')
}

# True when every file under $1 already exists, identical, under $2.
tree_unchanged() {
  local src="${1:-}" dst="${2:-}" rel
  [[ -d "$dst" ]] || return 1
  while IFS= read -r rel; do
    [[ -n "$rel" ]] || continue
    cmp -s "$src/$rel" "$dst/$rel" || return 1
  done < <(cd "$src" && find . \( -type f -o -type l \) | sed 's|^\./||')
  return 0
}

install_configs() {
  if ((NO_CONFIG)); then
    ui_section "Configurations"
    ui_info "Skipped (--no-config)."
    return 0
  fi

  ui_section "Configurations"
  local name src dst skip
  for name in "${CONFIG_DIRS[@]}"; do
    src="$ROOT/.config/$name"
    dst="$HOME_DIR/.config/$name"
    skip=""
    ui_info "Merging ~/.config/$name"

    # user.lua is yours: never shipped by the repo, never overwritten.
    if [[ "$name" == "hypr" ]]; then
      skip="user.lua"
      if [[ -e "$dst/user.lua" ]]; then
        USER_LUA_PRESERVED=1
        PRESERVED_COUNT=$((PRESERVED_COUNT + 1))
        record_change "preserved   .config/hypr/user.lua (existing settings kept)"
      fi
    fi

    if [[ -e "$dst" || -L "$dst" ]]; then
      if tree_unchanged "$src" "$dst"; then
        record_change "unchanged   .config/$name (already up to date, no backup needed)"
      else
        backup_path "$dst" "before merge"
      fi
    fi
    mkdir -p "$dst"

    copy_files_from "$src" "$dst" "$skip"

    # First install: create user.lua from the shipped example.
    if [[ "$name" == "hypr" && ! -e "$dst/user.lua" && -f "$src/user.lua.example" ]]; then
      cp -a "$src/user.lua.example" "$dst/user.lua"
      ADDED_COUNT=$((ADDED_COUNT + 1))
      record_change "added       .config/hypr/user.lua (from user.lua.example)"
    fi
  done
}

install_one_asset() {
  local src="${1:-}"
  local dst="${2:-}"
  local rel="${3:-}"

  [[ -f "$src" ]] || return 0

  if [[ -e "$dst" || -L "$dst" ]]; then
    if cmp -s "$src" "$dst"; then
      record_change "unchanged   ${dst#"$HOME_DIR"/}"
      return 0
    fi
    backup_path "$dst" "asset"
    record_change "overwritten ${dst#"$HOME_DIR"/}"
    OVERWRITTEN_COUNT=$((OVERWRITTEN_COUNT + 1))
  else
    record_change "added       ${dst#"$HOME_DIR"/}"
    ADDED_COUNT=$((ADDED_COUNT + 1))
  fi

  mkdir -p "$(dirname "$dst")"
  cp -a "$src" "$dst"
  log_event "asset $rel"
}

install_assets() {
  if ((NO_CONFIG || NO_ASSETS)); then
    return 0
  fi

  ui_section "Wallpapers and fonts"

  local wallpaper_dir="$HOME_DIR/Pictures/Wallpapers/dotfles"
  mkdir -p "$wallpaper_dir"
  local f
  if [[ -d "$ROOT/wallpapers" ]]; then
    for f in "$ROOT/wallpapers"/*; do
      [[ -f "$f" ]] || continue
      install_one_asset "$f" "$wallpaper_dir/$(basename "$f")" "wallpaper/$(basename "$f")"
    done
  fi

  if [[ -d "$ROOT/OptionalWallpapers" ]]; then
    mkdir -p "$wallpaper_dir/optional"
    for f in "$ROOT/OptionalWallpapers"/*; do
      [[ -f "$f" ]] || continue
      install_one_asset "$f" "$wallpaper_dir/optional/$(basename "$f")" "optional-wallpaper/$(basename "$f")"
    done
  fi
  ui_ok "Wallpapers installed in ~/Pictures/Wallpapers/dotfles"

  local font_dir="$HOME_DIR/.local/share/fonts/dotfles"
  local font_count=0
  mkdir -p "$font_dir"
  if [[ -d "$ROOT/fonts" ]]; then
    while IFS= read -r -d '' f; do
      install_one_asset "$f" "$font_dir/$(basename "$f")" "font/$(basename "$f")"
      font_count=$((font_count + 1))
    done < <(find "$ROOT/fonts" -type f \( -iname '*.ttf' -o -iname '*.otf' -o -iname '*.woff' -o -iname '*.woff2' \) -print0 2>/dev/null)
  fi

  if ((font_count > 0)); then
    have fc-cache && fc-cache -f "$font_dir" >/dev/null 2>&1 || true
    ui_ok "$font_count bundled font file(s) installed."
  fi

  install_nerd_font "$font_dir"
}

nerd_font_present() {
  have fc-list || return 1
  fc-list 2>/dev/null | grep -qi 'JetBrainsMono Nerd'
}

# Distro "jetbrains-mono" packages are NOT Nerd Fonts, so offer the official release.
install_nerd_font() {
  local font_dir="${1:-}"

  if nerd_font_present; then
    ui_ok "JetBrainsMono Nerd Font is installed."
    return 0
  fi

  ui_warn "JetBrainsMono Nerd Font was not found (icons in the prompt and Waybar need it)."

  if ! have curl || ! have tar; then
    ui_note "Install it from your distro or https://www.nerdfonts.com/ - see docs/POST_INSTALL.md."
    return 0
  fi

  if ! confirm "Download JetBrainsMono Nerd Font from the official Nerd Fonts release (github.com/ryanoasis/nerd-fonts)?" y; then
    ui_info "Skipped. See docs/POST_INSTALL.md to install it later."
    return 0
  fi

  local tmp url target f n=0
  url="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz"
  target="$font_dir/JetBrainsMonoNerdFont"
  tmp="$(mktemp -d)"

  if curl -fsSL --retry 2 -o "$tmp/font.tar.xz" "$url" && tar -xJf "$tmp/font.tar.xz" -C "$tmp" 2>/dev/null; then
    mkdir -p "$target"
    while IFS= read -r -d '' f; do
      cp -a "$f" "$target/"
      n=$((n + 1))
    done < <(find "$tmp" -type f -name 'JetBrainsMonoNerdFont-*.ttf' -print0)
    if ((n > 0)); then
      have fc-cache && fc-cache -f "$font_dir" >/dev/null 2>&1 || true
      record_change "added       .local/share/fonts/dotfles/JetBrainsMonoNerdFont ($n files)"
      log_event "downloaded JetBrainsMono Nerd Font ($n files)"
      ui_ok "JetBrainsMono Nerd Font installed ($n files)."
    else
      ui_warn "Downloaded archive had no JetBrainsMono Nerd Font files."
    fi
  else
    ui_warn "Could not download the font (offline, or xz support missing in tar)."
    ui_note "Install it manually - see docs/POST_INSTALL.md."
  fi
  rm -rf "$tmp"
}

install_scripts() {
  if ((NO_CONFIG || NO_SCRIPTS)); then
    return 0
  fi

  ui_section "Helper scripts"
  local bin_dir="$HOME_DIR/.local/bin"
  mkdir -p "$bin_dir"

  local f base dst
  if [[ -d "$ROOT/scripts" ]]; then
    for f in "$ROOT/scripts"/*; do
      [[ -f "$f" ]] || continue
      base="$(basename "$f")"
      [[ "$base" == README* ]] && continue
      dst="$bin_dir/$base"
      if [[ -e "$dst" || -L "$dst" ]]; then
        if cmp -s "$f" "$dst"; then
          record_change "unchanged   ${dst#"$HOME_DIR"/}"
        else
          backup_path "$dst" "script"
          record_change "overwritten ${dst#"$HOME_DIR"/}"
          OVERWRITTEN_COUNT=$((OVERWRITTEN_COUNT + 1))
        fi
      else
        record_change "added       ${dst#"$HOME_DIR"/}"
        ADDED_COUNT=$((ADDED_COUNT + 1))
      fi
      cp -a "$f" "$dst"
      chmod +x "$dst"
      log_event "script $dst"
    done
  fi

  # Make every helper inside the copied configs executable.
  if [[ -d "$HOME_DIR/.config/waybar/scripts" ]]; then
    find "$HOME_DIR/.config/waybar/scripts" -type f -name '*.sh' -exec chmod +x {} + 2>/dev/null || true
  fi
  if [[ -x "$bin_dir/velocity-wallpaper-cycle" ]]; then
    ui_ok "Wallpaper helper is executable."
  fi
  ui_ok "Scripts installed in ~/.local/bin"
}

install_docs() {
  if ((NO_CONFIG)); then
    return 0
  fi

  ui_section "Local documentation"
  local docs_dir="$HOME_DIR/.local/share/dotfles/docs"
  mkdir -p "$docs_dir"

  if [[ -d "$ROOT/docs" ]]; then
    cp -a "$ROOT/docs/." "$docs_dir/" 2>/dev/null || true
  fi
  for f in README.md CREDITS.md CHANGELOG.md; do
    [[ -f "$ROOT/$f" ]] || continue
    cp -a "$ROOT/$f" "$HOME_DIR/.local/share/dotfles/$f" 2>/dev/null || true
  done
  record_change "installed   .local/share/dotfles/docs"
  ui_ok "Guides copied to ~/.local/share/dotfles/docs"
}

write_user_lua() {
  local target="${1:-}"
  local kb_layout="${2:-us}"
  local terminal="${3:-kitty}"
  local welcome="${4:-true}"
  local monitors_block="${5:-}"

  [[ -n "$target" ]] || return 0

  # bash 5.2+ treats '&' in ${var//pat/repl} as "the matched text"; turn that off.
  shopt -u patsub_replacement 2>/dev/null || true

  local template
  template="$(cat <<'EOF'
-- =========================================================
-- Mochii // dotfles // user overrides
-- =========================================================
-- This is the only file you need to edit for your own setup.
-- Re-running setup.sh preserves this file.
--
-- Find monitor names with:   hyprctl monitors all
-- Find keyboard names with:  hyprctl devices
-- =========================================================

return {
    -- Programs -------------------------------------------------
    terminal     = "__TERMINAL__",
    file_manager = "kitty -e yazi",
    menu         = "fuzzel",
    lock         = "hyprlock",

    -- Keyboard -------------------------------------------------
    keyboard = {
        layout  = "__KB_LAYOUT__",
        variant = "",
        options = "",
    },

    -- Monitors -------------------------------------------------
    -- Leave this list empty to auto-place every monitor.
    -- Example:
    -- { output = "DP-1", mode = "1920x1080@240", position = "0x0", scale = 1 },
    monitors = {
__MONITORS__
    },

    -- Cursor ---------------------------------------------------
    cursor = {
        theme = "Adwaita",
        size  = 24,
    },

    -- Touchpad -------------------------------------------------
    touchpad = {
        natural_scroll = false,
        tap_to_click   = true,
    },

    -- First-login welcome window -------------------------------
    -- Shows the keybind cheat sheet and post-install checklist.
    welcome = __WELCOME__,

    -- Autostart -------------------------------------------------
    -- Remove entries you do not use, or append your own.
    autostart = {
        "waybar",
        "mako",
        "~/.local/bin/dotfles-session",
        "~/.local/bin/velocity-wallpaper-cycle",
    },

    -- Extra keybinds -------------------------------------------
    -- Each entry runs a shell command. Add as many as you like.
    -- { mods = "SUPER", key = "B", command = "firefox" },
    custom_binds = {
    },
}
EOF
)"

  local terminal_escaped kb_escaped
  terminal_escaped="$(lua_escape "$terminal")"
  kb_escaped="$(lua_escape "$kb_layout")"

  if [[ -z "$monitors_block" ]]; then
    monitors_block='        -- { output = "DP-1", mode = "preferred", position = "auto", scale = 1 },'
  fi
  [[ "$welcome" == "true" || "$welcome" == "false" ]] || welcome="true"

  template="${template//__TERMINAL__/$terminal_escaped}"
  template="${template//__KB_LAYOUT__/$kb_escaped}"
  template="${template//__MONITORS__/$monitors_block}"
  template="${template//__WELCOME__/$welcome}"

  printf '%s\n' "$template" >"$target"

  record_change "configured  .config/hypr/user.lua"
  log_event "wrote user.lua"
}

configure_user() {
  if ((NO_CONFIG || NO_CUSTOMIZE)); then
    return 0
  fi

  local target="$HOME_DIR/.config/hypr/user.lua"
  [[ -f "$target" ]] || return 0

  if ((USER_LUA_PRESERVED)); then
    ui_section "Personal settings"
    ui_info "Kept your existing ~/.config/hypr/user.lua"
    ui_note "New defaults live in the repository's .config/hypr/user.lua.example."
    return 0
  fi

  ui_section "Personal settings"

  if [[ ! -t 0 || "${ASSUME_YES:-0}" -eq 1 ]]; then
    ui_info "Using safe defaults (auto monitors, us keyboard, kitty terminal)."
    ui_note "Edit ~/.config/hypr/user.lua any time to change them."
    return 0
  fi

  local kb_layout terminal welcome_choice monitors_block scale_val
  kb_layout="$(ask 'Keyboard layout' 'us')"
  terminal="$(ask 'Terminal command' 'kitty')"
  if confirm "Show the keybind welcome window on Hyprland login?" y; then
    welcome_choice="true"
  else
    welcome_choice="false"
  fi

  monitors_block=""
  if confirm "Configure your monitors now? (you can also edit user.lua later)" n; then
    ui_note "Tip: run 'hyprctl monitors all' in a Hyprland session to see output names and modes."
    local output mode position scale
    while :; do
      output="$(ask 'Monitor output (blank to finish)')"
      [[ -n "$output" ]] || break
      mode="$(ask 'Mode (preferred or 1920x1080@144)' 'preferred')"
      position="$(ask 'Position (auto or 1920x0)' 'auto')"
      scale="$(ask 'Scale (1, 1.25, 1.5, ...)' '1')"
      if [[ "$scale" =~ ^[0-9]+([.][0-9]+)?$ ]]; then
        scale_val="$scale"
      else
        scale_val="\"$(lua_escape "$scale")\""
      fi
      monitors_block+="        { output = \"$(lua_escape "$output")\", mode = \"$(lua_escape "$mode")\", position = \"$(lua_escape "$position")\", scale = $scale_val },"
      monitors_block+=$'\n'
    done
  fi

  write_user_lua "$target" "$kb_layout" "$terminal" "$welcome_choice" "$monitors_block"
  ui_ok "Personal settings saved to ~/.config/hypr/user.lua"
}

change_shell() {
  if ((NO_SHELL)); then
    ui_section "Login shell"
    ui_info "Skipped (--no-shell)."
    return 0
  fi

  ui_section "Login shell"

  if [[ "${SHELL:-}" == *fish ]]; then
    ui_ok "Your login shell is already fish."
    return 0
  fi

  if ! have fish; then
    ui_warn "Fish is not installed; the login shell was not changed."
    return 0
  fi

  if ((FORCE_SHELL)); then
    ui_info "Changing the login shell (--shell)."
  else
    if ((ASSUME_YES)) || [[ ! -t 0 ]]; then
      ui_info "Login shell left unchanged (unattended run)."
      ui_note "Change it later with: chsh -s \"\$(command -v fish)\"   (or rerun with --shell)"
      return 0
    fi
    if ! confirm "Change your login shell to fish?" y; then
      ui_info "Login shell left unchanged."
      return 0
    fi
  fi

  local fish_bin
  fish_bin="$(command -v fish)"

  if [[ -r /etc/shells ]] && ! grep -qxF "$fish_bin" /etc/shells; then
    ui_info "Adding $fish_bin to /etc/shells"
    run_priv sh -c 'printf "%s\n" "$1" >> /etc/shells' sh "$fish_bin" >/dev/null 2>&1 || \
      ui_warn "Could not update /etc/shells automatically."
  fi

  if chsh -s "$fish_bin" >/dev/null 2>&1; then
    ui_ok "Login shell changed to $fish_bin"
    record_change "configured  login shell -> $fish_bin"
    log_event "chsh $fish_bin"
    return 0
  fi

  if run_priv chsh -s "$fish_bin" "$(id -un)" >/dev/null 2>&1; then
    ui_ok "Login shell changed to $fish_bin"
    record_change "configured  login shell -> $fish_bin"
    log_event "chsh $fish_bin (privileged)"
    return 0
  fi

  ui_warn "Could not change the login shell automatically."
  ui_note "Run this yourself after setup: chsh -s $fish_bin"
  ui_note "Until then, start it with: exec fish"
}

print_summary() {
  ui_section "Installation summary"

  local added overwritten backed preserved
  added="$(grep -c '^added ' "$CHANGES_FILE" 2>/dev/null || true)"
  overwritten="$(grep -c '^overwritten ' "$CHANGES_FILE" 2>/dev/null || true)"
  backed="$(grep -c '^backup ' "$CHANGES_FILE" 2>/dev/null || true)"
  preserved="$(grep -c '^preserved ' "$CHANGES_FILE" 2>/dev/null || true)"

  ui_kv "Added" "${added:-0} file(s)"
  ui_kv "Overwritten" "${overwritten:-0} file(s)"
  ui_kv "Backed up" "${backed:-0} item(s)"
  ui_kv "Preserved" "${preserved:-0} file(s)"
  ui_kv "Backup folder" "$BACKUP_ROOT"
  ui_kv "Change list" "$CHANGES_FILE"
  ui_kv "Install log" "$LOG_FILE"

  print_missing_packages

  ui_section "Next steps"
  ui_note "Read: ~/.local/share/dotfles/docs/POST_INSTALL.md"
  ui_note "Tune monitors/keybinds in: ~/.config/hypr/user.lua"
  ui_note "Run: dotfles-doctor        (after logging into Hyprland)"
  ui_note "Run: dotfles-welcome       (see the keybind cheat sheet)"
  if [[ "${SHELL:-}" != *fish ]]; then
    ui_note "Start fish now with: exec fish"
  fi
  ui_note "Log out and choose Hyprland in your display manager."
  printf '\n%s  Welcome to dotfles - made by Mochii.%s\n\n' "${C_PURPLE}${C_BOLD}" "${C_RESET}"
}
