#!/usr/bin/env bash
# Distribution and package-manager detection.

detect_distro() {
  DISTRO_ID="linux"
  DISTRO_NAME="Linux"
  DISTRO_LIKE=""

  # Read os-release in subshells so its VERSION/NAME/ID never overwrite ours.
  if [[ -r /etc/os-release ]]; then
    local v
    v="$(. /etc/os-release; printf '%s' "${ID:-}")"
    [[ -n "$v" ]] && DISTRO_ID="$v"
    v="$(. /etc/os-release; printf '%s' "${PRETTY_NAME:-${NAME:-}}")"
    [[ -n "$v" ]] && DISTRO_NAME="$v"
    DISTRO_LIKE="$(. /etc/os-release; printf '%s' "${ID_LIKE:-}")"
  fi
  export DISTRO_ID DISTRO_NAME DISTRO_LIKE
}

detect_pm() {
  PM=""
  PM_LABEL="not detected"
  PM_FAMILY="unknown"

  if have moss; then
    PM="moss"; PM_LABEL="moss (Aeryn OS)"; PM_FAMILY="aeryn"
  elif have rpm-ostree; then
    PM="ostree"; PM_LABEL="rpm-ostree (immutable Fedora)"; PM_FAMILY="fedora"
  elif have pacman; then
    PM="pacman"; PM_LABEL="pacman (Arch family)"; PM_FAMILY="arch"
  elif have dnf; then
    PM="dnf"; PM_LABEL="dnf (Fedora family)"; PM_FAMILY="fedora"
  elif have apt-get; then
    PM="apt"; PM_LABEL="apt (Debian/Ubuntu family)"; PM_FAMILY="debian"
  elif have apk; then
    PM="apk"; PM_LABEL="apk (Alpine Linux)"; PM_FAMILY="alpine"
  elif have emerge; then
    PM="emerge"; PM_LABEL="Portage (Gentoo)"; PM_FAMILY="gentoo"
  fi
}

pm_hint() {
  case "${PM:-}" in
    pacman)
      printf '%s' "Arch-family systems: enable the [extra] repository. AUR helpers such as yay/paru are optional."
      ;;
    dnf)
      printf '%s' "Fedora-family systems: RPM Fusion is not required for this base set, but some optional tools may live in external repositories."
      ;;
    ostree)
      printf '%s' "Immutable Fedora: packages are layered with rpm-ostree. Reboot after the install, then run ./setup.sh --no-packages to apply configs if you prefer."
      ;;
    apt)
      printf '%s' "Debian/Ubuntu: Hyprland and Yazi are missing from many stable releases. Use a newer release or a community repository for those components."
      ;;
    apk)
      printf '%s' "Alpine: enable the community repository in /etc/apk/repositories. Some Wayland tools need the testing repository."
      ;;
    emerge)
      printf '%s' "Gentoo: Hyprland lives in the GURU overlay. Run: eselect repository enable guru && emerge --sync"
      ;;
    moss)
      printf '%s' "Aeryn OS: package names are still evolving. The installer reports anything it cannot resolve; check with: moss search <name>"
      ;;
    *)
      printf '%s' "No supported package manager detected. Install the dependencies manually, then rerun with --no-packages."
      ;;
  esac
}
