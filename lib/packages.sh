#!/usr/bin/env bash
# Package groups and installation logic for each supported package manager.

PKG_BASE=()
PKG_DESKTOP=()
PKG_FONTS=()
PKG_OPTIONAL=()
MISSING_PACKAGES=()

select_packages() {
  case "${PM:-}" in
    pacman)
      PKG_BASE=(
        fish kitty neovim waybar fastfetch fuzzel yazi gtk3 gtk4
        zoxide bc fontconfig tree ripgrep fd git curl
      )
      PKG_DESKTOP=(
        hyprland hyprlock grim slurp wl-clipboard playerctl wireplumber
        pipewire pipewire-pulse pavucontrol mako brightnessctl swaybg
        network-manager-applet xdg-desktop-portal-hyprland
        hyprpolkitagent qt5-wayland qt6-wayland
      )
      PKG_FONTS=(ttf-jetbrains-mono-nerd)
      PKG_OPTIONAL=(lazygit unzip nodejs npm python-pynvim)
      ;;
    dnf|ostree)
      PKG_BASE=(
        fish kitty neovim waybar fastfetch fuzzel yazi gtk3 gtk4
        zoxide bc fontconfig tree ripgrep fd-find git curl
      )
      PKG_DESKTOP=(
        hyprland hyprlock grim slurp wl-clipboard playerctl wireplumber
        pipewire pipewire-pulseaudio pavucontrol mako brightnessctl swaybg
        network-manager-applet xdg-desktop-portal-hyprland
        hyprpolkitagent qt5-qtwayland qt6-qtwayland
      )
      PKG_FONTS=(jetbrains-mono-fonts-all)
      PKG_OPTIONAL=(lazygit unzip nodejs npm)
      ;;
    apt)
      PKG_BASE=(
        fish kitty neovim waybar fastfetch fuzzel yazi libgtk-3-0 libgtk-4-1
        zoxide bc fontconfig tree ripgrep fd-find git curl
      )
      PKG_DESKTOP=(
        hyprland hyprlock grim slurp wl-clipboard playerctl wireplumber
        pipewire pipewire-pulse pavucontrol mako-notifier brightnessctl swaybg
        network-manager-gnome xdg-desktop-portal-hyprland
        qt5-wayland qt6-wayland
      )
      PKG_FONTS=(fonts-jetbrains-mono)
      PKG_OPTIONAL=(lazygit unzip nodejs npm)
      ;;
    apk)
      PKG_BASE=(
        fish kitty neovim waybar fastfetch fuzzel yazi gtk+3.0 gtk4.0
        zoxide bc fontconfig tree ripgrep fd git curl
      )
      PKG_DESKTOP=(
        hyprland hyprlock grim slurp wl-clipboard playerctl wireplumber
        pipewire pipewire-pulse pavucontrol mako brightnessctl swaybg
        network-manager-applet xdg-desktop-portal-hyprland
        polkit-elogind
      )
      PKG_FONTS=(font-jetbrains-mono-nerd font-jetbrains-mono)
      PKG_OPTIONAL=(lazygit unzip nodejs npm)
      ;;
    emerge)
      PKG_BASE=(
        app-shells/fish x11-terms/kitty app-editors/neovim gui-apps/waybar
        app-misc/fastfetch gui-apps/fuzzel app-misc/yazi x11-libs/gtk+:3
        gui-libs/gtk:4 app-shells/zoxide sys-devel/bc media-libs/fontconfig
        app-misc/tree sys-apps/ripgrep sys-apps/fd dev-vcs/git net-misc/curl
      )
      PKG_DESKTOP=(
        gui-wm/hyprland gui-apps/hyprlock gui-apps/grim gui-apps/slurp
        gui-apps/wl-clipboard media-sound/playerctl media-video/wireplumber
        media-video/pipewire media-sound/pavucontrol gui-apps/mako
        app-misc/brightnessctl gui-apps/swaybg net-misc/networkmanager
        gui-libs/xdg-desktop-portal-hyprland
      )
      PKG_FONTS=(media-fonts/jetbrains-mono)
      PKG_OPTIONAL=(dev-vcs/lazygit app-arch/unzip net-libs/nodejs)
      ;;
    moss)
      PKG_BASE=(
        fish kitty neovim waybar fastfetch fuzzel yazi zoxide bc fontconfig
        tree ripgrep fd git curl
      )
      PKG_DESKTOP=(
        hyprland hyprlock grim slurp wl-clipboard playerctl wireplumber
        pipewire pavucontrol mako brightnessctl swaybg
        xdg-desktop-portal-hyprland
      )
      PKG_FONTS=(jetbrains-mono-fonts font-jetbrains-mono-nerd)
      PKG_OPTIONAL=(lazygit unzip nodejs npm)
      ;;
  esac

  if [[ -n "${DOTFLES_EXTRA_PACKAGES:-}" ]]; then
    # shellcheck disable=SC2206
    local extra=(${DOTFLES_EXTRA_PACKAGES})
    PKG_OPTIONAL+=("${extra[@]}")
  fi
}

pkg_install_group() {
  case "${PM:-}" in
    pacman)
      run_priv pacman -S --needed --noconfirm "$@"
      ;;
    dnf)
      run_priv dnf install -y "$@"
      ;;
    ostree)
      run_priv rpm-ostree install --idempotent -y "$@"
      ;;
    apt)
      run_priv apt-get install -y "$@"
      ;;
    apk)
      run_priv apk add --no-cache "$@"
      ;;
    emerge)
      run_priv emerge --ask=n --noreplace --quiet "$@"
      ;;
    moss)
      if run_priv moss package add "$@" 2>/dev/null; then
        return 0
      fi
      # Older moss releases used a flat command structure.
      run_priv moss install "$@"
      ;;
    *)
      return 1
      ;;
  esac
}

install_group() {
  local label="${1:-Packages}"
  shift || true
  (($#)) || return 0

  ui_info "Installing ${label,,}: $*"
  log_event "install ${label}: $*"

  if pkg_install_group "$@"; then
    ui_ok "${label} installed."
    return 0
  fi

  ui_warn "${label} group did not resolve as a whole; retrying individually."
  local pkg
  for pkg in "$@"; do
    if pkg_install_group "$pkg" >/dev/null 2>&1; then
      ui_ok "${pkg}"
    else
      ui_warn "unavailable: ${pkg}"
      MISSING_PACKAGES+=("$pkg")
    fi
  done
}

install_packages() {
  if ((NO_PACKAGES)); then
    ui_section "Packages"
    ui_info "Skipped (--no-packages)."
    return 0
  fi

  select_packages

  ui_section "Packages"
  ui_kv "Distribution" "$DISTRO_NAME"
  ui_kv "Package manager" "$PM_LABEL"

  if [[ -z "${PM:-}" ]]; then
    ui_warn "No supported package manager detected."
    ui_note "$(pm_hint)"
    ui_note "Rerun with --no-packages after installing dependencies manually."
    return 0
  fi

  if [[ "${PM}" == "apt" ]]; then
    ui_info "Refreshing APT package lists..."
    run_priv apt-get update || ui_warn "apt-get update failed; continuing with the cached lists."
  fi

  install_group "Core tools" "${PKG_BASE[@]}"
  install_group "Hyprland desktop" "${PKG_DESKTOP[@]}"
  install_group "Fonts" "${PKG_FONTS[@]}"
  install_group "Optional extras" "${PKG_OPTIONAL[@]}"

  if ((${#MISSING_PACKAGES[@]})); then
    # Deduplicate without relying on sort.
    local -a unique_missing=()
    while IFS= read -r pkg; do
      [[ -n "$pkg" ]] && unique_missing+=("$pkg")
    done < <(dedupe_words "${MISSING_PACKAGES[@]}")
    MISSING_PACKAGES=("${unique_missing[@]}")
  fi
}

print_missing_packages() {
  ((${#MISSING_PACKAGES[@]})) || return 0

  ui_section "Packages that need attention"
  ui_item "${MISSING_PACKAGES[*]}"
  ui_note "$(pm_hint)"
  ui_note "The rest of the dotfiles were still installed. Rerun ./setup.sh --no-config after installing them."
}
