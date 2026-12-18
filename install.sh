#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_SUFFIX=".bak.$(date +%Y%m%d-%H%M%S)"
AUTO_YES=false
TARGET=""

# Parse arguments
for arg in "$@"; do
  case "$arg" in
    niri|umbriel|both)
      TARGET="$arg"
      ;;
    -y|--yes)
      AUTO_YES=true
      ;;
    -h|--help)
      cat << 'USAGE'
Usage: ./install.sh [niri|umbriel|both] [--yes]

Options:
  niri      Symlink Niri + shared configs
  umbriel   Symlink Umbriel + shared configs
  both      Symlink both Niri and Umbriel + shared configs
  -y, --yes Skip interactive prompts (v5 compatibility confirmation)
  -h, --help Show this help message
USAGE
      exit 0
      ;;
    *)
      echo "Unknown option: $arg"
      echo "Run './install.sh --help' for usage."
      exit 1
      ;;
  esac
done

echo "================================================================"
echo "  noctalia-niri-umbriel dotfiles installer"
echo "================================================================"
echo ""
echo "WARNING: These configurations were created for the Noctalia v5"
echo "series (tested with v5.8.0, Umbriel v1.1.0, Niri 26.04)."
echo "They may NOT be compatible with Noctalia v6 or newer breaking"
echo "releases."
echo ""

if ! $AUTO_YES; then
  read -r -p "Do you confirm you want to continue? [y/N]: " confirm
  case "${confirm,,}" in
    y|yes) ;;
    *)
      echo "Aborted. No changes were made."
      exit 0
      ;;
  esac
  echo ""
fi

# Detect installed compositors
HAS_NIRI=false
HAS_UMBRIEL=false
command -v niri >/dev/null 2>&1 && HAS_NIRI=true
command -v umbriel >/dev/null 2>&1 && HAS_UMBRIEL=true

echo "Detected compositors:"
if $HAS_NIRI; then
  echo "  [installed]     niri    ($(niri --version 2>/dev/null | head -n1 || echo 'unknown'))"
else
  echo "  [not installed] niri    (will remain disabled until installed)"
fi
if $HAS_UMBRIEL; then
  echo "  [installed]     umbriel ($(umbriel --version 2>/dev/null | head -n1 || echo 'unknown'))"
else
  echo "  [not installed] umbriel (will remain disabled until installed)"
fi
echo ""

# Prompt for target if not given
if [[ -z "$TARGET" ]]; then
  echo "Choose which compositor configuration to install:"
  echo "  1) umbriel"
  echo "  2) niri"
  echo "  3) both"
  read -r -p "Selection [1/2/3]: " choice
  case "$choice" in
    1|umbriel) TARGET="umbriel" ;;
    2|niri)    TARGET="niri" ;;
    3|both)    TARGET="both" ;;
    *)
      echo "Invalid selection. Aborted."
      exit 1
      ;;
  esac
  echo ""
fi

INSTALL_NIRI=false
INSTALL_UMBRIEL=false

case "$TARGET" in
  niri)
    INSTALL_NIRI=true
    ;;
  umbriel)
    INSTALL_UMBRIEL=true
    ;;
  both)
    INSTALL_NIRI=true
    INSTALL_UMBRIEL=true
    ;;
esac

# Keep uninstalled compositors disabled
if $INSTALL_NIRI && ! $HAS_NIRI; then
  echo "NOTE: 'niri' is not installed on this system — leaving niri config disabled."
  echo "      Install niri explicitly first, then re-run './install.sh niri' (or 'both')."
  INSTALL_NIRI=false
fi

if $INSTALL_UMBRIEL && ! $HAS_UMBRIEL; then
  echo "NOTE: 'umbriel' is not installed on this system — leaving umbriel config disabled."
  echo "      Install umbriel explicitly first, then re-run './install.sh umbriel' (or 'both')."
  INSTALL_UMBRIEL=false
fi

echo ""

link_file() {
  local src="$1"
  local dst="$2"

  mkdir -p "$(dirname "$dst")"

  if [[ -L "$dst" ]]; then
    local current
    current="$(readlink -f "$dst" || true)"
    if [[ "$current" == "$src" ]]; then
      echo "  [ok]      $dst (already linked)"
      return
    fi
    rm -f "$dst"
  elif [[ -e "$dst" ]]; then
    mv "$dst" "${dst}${BACKUP_SUFFIX}"
    echo "  [backup]  $dst -> ${dst}${BACKUP_SUFFIX}"
  fi

  ln -s "$src" "$dst"
  echo "  [linked]  $dst -> $src"
}

echo "Linking shared configs..."
link_file "$REPO_DIR/noctalia/config.toml"       "$HOME/.config/noctalia/config.toml"
link_file "$REPO_DIR/noctalia/settings.toml"     "$HOME/.local/state/noctalia/settings.toml"
link_file "$REPO_DIR/fastfetch/config.jsonc"     "$HOME/.config/fastfetch/config.jsonc"
link_file "$REPO_DIR/local-bin/wvkbd-toggle"     "$HOME/.local/bin/wvkbd-toggle"

if $INSTALL_UMBRIEL; then
  echo ""
  echo "Linking Umbriel configs..."
  link_file "$REPO_DIR/umbriel/config.toml"                     "$HOME/.config/umbriel/config.toml"
  link_file "$REPO_DIR/xdg-desktop-portal/umbriel-portals.conf" "$HOME/.config/xdg-desktop-portal/umbriel-portals.conf"
fi

if $INSTALL_NIRI; then
  echo ""
  echo "Linking Niri configs..."
  link_file "$REPO_DIR/niri/config.kdl"                      "$HOME/.config/niri/config.kdl"
  link_file "$REPO_DIR/niri/noctalia.kdl"                    "$HOME/.config/niri/noctalia.kdl"
  link_file "$REPO_DIR/niri/cfg"                             "$HOME/.config/niri/cfg"
  link_file "$REPO_DIR/xdg-desktop-portal/niri-portals.conf" "$HOME/.config/xdg-desktop-portal/niri-portals.conf"
fi

# Flatpak global portal overrides
echo ""
if command -v flatpak >/dev/null 2>&1; then
  echo "Applying global Flatpak portal overrides..."
  flatpak override --user --env=GTK_USE_PORTAL=1
  flatpak override --user --env=QT_QPA_PLATFORMTHEME=xdgdesktopportal
  echo "  [ok]      GTK_USE_PORTAL=1 & QT_QPA_PLATFORMTHEME=xdgdesktopportal"
else
  echo "Skipping Flatpak overrides (flatpak not installed)."
fi

# Validate Umbriel config
if $INSTALL_UMBRIEL && $HAS_UMBRIEL; then
  echo ""
  echo "Validating Umbriel config..."
  umbriel config validate -c "$HOME/.config/umbriel/config.toml"
fi

# Check dependencies
echo ""
echo "Checking dependencies..."
MISSING=()
for dep in noctalia luciole fastfetch kitty magick wvkbd-mobintl flatpak; do
  if ! command -v "$dep" >/dev/null 2>&1; then
    MISSING+=("$dep")
  fi
done

if [[ ${#MISSING[@]} -eq 0 ]]; then
  echo "  [ok]      All dependencies found!"
else
  echo "  [missing] ${MISSING[*]}"
  echo "  Install the missing packages for full functionality (e.g. wvkbd for the OSK widget)."
fi

echo ""
echo "Done!"
