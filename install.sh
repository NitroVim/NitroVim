#!/usr/bin/env bash

set -Eeuo pipefail

ARCHIVE_URL="${NITROVIM_ARCHIVE_URL:-https://github.com/NitroVim/NitroVim/archive/refs/heads/main.tar.gz}"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
TMP_DIR=""

# Colors
if [[ -t 1 ]]; then
  RED='\033[0;31m'
  GREEN='\033[0;32m'
  YELLOW='\033[0;33m'
  BLUE='\033[0;34m'
  RESET='\033[0m'
else
  RED=''
  GREEN=''
  YELLOW=''
  BLUE=''
  RESET=''
fi

info() {
  printf "${BLUE}[INFO]${RESET} %s\n" "$1"
}

success() {
  printf "${GREEN}[OK]${RESET} %s\n" "$1"
}

warn() {
  printf "${YELLOW}[WARN]${RESET} %s\n" "$1"
}

error() {
  printf "${RED}[ERROR]${RESET} %s\n" "$1" >&2
}

die() {
  error "$1"
  exit 1
}

cleanup() {
  if [[ -n "$TMP_DIR" && -d "$TMP_DIR" ]]; then
    rm -rf "$TMP_DIR"
  fi
}

trap cleanup EXIT
trap 'error "Installation failed at line $LINENO."' ERR

# Detect package manager
detect_package_manager() {
  if command -v pacman >/dev/null 2>&1; then
    printf 'pacman'
  elif command -v apt-get >/dev/null 2>&1; then
    printf 'apt'
  elif command -v dnf >/dev/null 2>&1; then
    printf 'dnf'
  elif command -v zypper >/dev/null 2>&1; then
    printf 'zypper'
  else
    printf 'unknown'
  fi
}

install_package() {
  local package="$1"
  local manager
  manager="$(detect_package_manager)"

  info "Installing $package..."

  case "$manager" in
    pacman)
      sudo pacman -S --needed --noconfirm "$package"
      ;;
    apt)
      sudo apt-get update
      sudo apt-get install -y "$package"
      ;;
    dnf)
      sudo dnf install -y "$package"
      ;;
    zypper)
      sudo zypper --non-interactive install "$package"
      ;;
    *)
      die "Unsupported package manager. Install $package manually."
      ;;
  esac
}

ensure_command() {
  local command="$1"
  local package="$2"

  if command -v "$command" >/dev/null 2>&1; then
    success "$command is already installed."
  else
    install_package "$package"
    command -v "$command" >/dev/null 2>&1 ||
      die "$command is still unavailable after installation."
    success "$command installed successfully."
  fi
}

# Check dependencies
info "Checking dependencies..."

ensure_command git git
ensure_command curl curl
ensure_command tar tar
ensure_command unzip unzip
ensure_command rg ripgrep
ensure_command nvim neovim

# Check Neovim version
nvim_version_line="$(nvim --version | head -n 1)"
nvim_version="$(printf '%s\n' "$nvim_version_line" | sed -E 's/^NVIM v?([0-9]+)\.([0-9]+).*/\1 \2/')"
read -r nvim_major nvim_minor <<< "$nvim_version"

if [[ ! "${nvim_major:-}" =~ ^[0-9]+$ || ! "${nvim_minor:-}" =~ ^[0-9]+$ ]]; then
  die "Could not determine Neovim version from: $nvim_version_line"
fi

if (( nvim_major == 0 && nvim_minor < 12 )); then
  die "Neovim >= 0.12 is required (found: $nvim_version_line). Install a newer Neovim and rerun."
fi

# Optional and feature-specific tools
check_optional_command() {
  local command="$1"
  local note="$2"

  if command -v "$command" >/dev/null 2>&1; then
    success "$command is already installed."
  else
    warn "$command was not found. $note"
  fi
}

if command -v fd >/dev/null 2>&1 || command -v fdfind >/dev/null 2>&1; then
  success "fd is already installed."
else
  warn "fd was not found. Telescope file finding may fall back to a slower method."
fi

check_optional_command node "Node.js >= 18 is needed for some language servers."
check_optional_command npm "npm is needed for some language servers."
check_optional_command cc "A C compiler is needed to build Treesitter parsers."
check_optional_command tree-sitter "The tree-sitter CLI is used by Treesitter."

if command -v lazygit >/dev/null 2>&1; then
  success "lazygit is already installed."
else
  warn "lazygit was not found. Lazygit integration will be unavailable (optional)."
fi

# Check font tools
if ! command -v fc-list >/dev/null 2>&1; then
  warn "Fontconfig is missing. Font detection will be skipped."
elif fc-list : family | grep -Fqi 'JetBrainsMonoNL Nerd Font'; then
  success "JetBrainsMonoNL Nerd Font is installed."
else
  warn "JetBrainsMonoNL Nerd Font was not found."
  warn "Install the Nerd Font separately if NitroVim requires it."
fi

# Protect existing configurations
if [[ -e "$CONFIG_DIR" || -L "$CONFIG_DIR" ]]; then
  if [[ -d "$CONFIG_DIR" ]] &&
     [[ ! -L "$CONFIG_DIR" ]] &&
     [[ -z "$(find "$CONFIG_DIR" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
    rmdir -- "$CONFIG_DIR"
  else
    die "$CONFIG_DIR already exists. Back it up or move it before installing."
  fi
fi

# Download NitroVim
mkdir -p "$(dirname "$CONFIG_DIR")"

TMP_DIR="$(mktemp -d)"
archive="$TMP_DIR/nitrovim.tar.gz"
extract_dir="$TMP_DIR/src"
mkdir -p "$extract_dir"

info "Downloading NitroVim..."
curl --fail --location --retry 3 --silent --show-error \
  "$ARCHIVE_URL" \
  --output "$archive"

info "Extracting NitroVim..."
tar --extract --gzip \
  --file "$archive" \
  --directory "$extract_dir" \
  --strip-components=1

[[ -f "$extract_dir/init.lua" ]] ||
  die "Downloaded archive does not look like NitroVim."

mv "$extract_dir" "$CONFIG_DIR"

success "NitroVim installed successfully."
printf '\n'

info "Start NitroVim with: nvim"
info "First launch may download plugins and dependencies."
