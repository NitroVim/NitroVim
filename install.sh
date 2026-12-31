#!/usr/bin/env bash

set -euo pipefail

REPO_URL="${NITROVIM_REPO_URL:-https://github.com/NitroVim/NitroVim.git}"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
TMP_DIR=""
PACKAGE_MANAGER=""
APT_UPDATED=0
ORIGINAL_PATH="$PATH"
LOCAL_BIN_PATH_ADDED=0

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

TMP_DIR="$(mktemp -d)"

detect_package_manager() {
  if [[ "$(uname -s)" == "Darwin" ]] && command -v brew >/dev/null 2>&1; then
    printf 'brew'
  elif command -v pacman >/dev/null 2>&1; then
    printf 'pacman'
  elif command -v apt-get >/dev/null 2>&1; then
    printf 'apt'
  elif command -v dnf >/dev/null 2>&1; then
    printf 'dnf'
  elif command -v zypper >/dev/null 2>&1; then
    printf 'zypper'
  elif command -v apk >/dev/null 2>&1; then
    printf 'apk'
  elif command -v brew >/dev/null 2>&1; then
    printf 'brew'
  else
    printf 'unknown'
  fi
}

run_privileged() {
  if [[ "$(id -u)" -eq 0 ]]; then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    warn "This action requires root privileges, but sudo is not available."
    return 1
  fi
}

install_package() {
  local package="$1"

  case "$PACKAGE_MANAGER" in
    brew)
      brew install "$package"
      ;;
    pacman)
      run_privileged pacman -S --needed --noconfirm "$package"
      ;;
    apt)
      if (( APT_UPDATED == 0 )); then
        run_privileged env DEBIAN_FRONTEND=noninteractive apt-get update || return 1
        APT_UPDATED=1
      fi
      run_privileged env DEBIAN_FRONTEND=noninteractive apt-get install -y "$package"
      ;;
    dnf)
      run_privileged dnf install -y "$package"
      ;;
    zypper)
      run_privileged zypper --non-interactive install "$package"
      ;;
    apk)
      run_privileged apk add --no-cache "$package"
      ;;
    *)
      warn "No supported package manager found; cannot install '$package' automatically."
      return 1
      ;;
  esac
}

packages_for() {
  local manager="$1"
  local tool="$2"

  case "$manager" in
    apt)
      case "$tool" in
        rg) printf 'ripgrep\n' ;;
        fd) printf 'fd-find\n' ;;
        node) printf 'nodejs\nnpm\n' ;;
        cc) printf 'build-essential\n' ;;
        tree_sitter) printf 'tree-sitter-cli\n' ;;
        *) printf '%s\n' "$tool" ;;
      esac
      ;;
    pacman)
      case "$tool" in
        rg) printf 'ripgrep\n' ;;
        node) printf 'nodejs\nnpm\n' ;;
        cc) printf 'base-devel\n' ;;
        tree_sitter) printf 'tree-sitter-cli\n' ;;
        *) printf '%s\n' "$tool" ;;
      esac
      ;;
    dnf)
      case "$tool" in
        rg) printf 'ripgrep\n' ;;
        node) printf 'nodejs\nnpm\n' ;;
        cc) printf 'gcc\ngcc-c++\nmake\n' ;;
        tree_sitter) printf 'tree-sitter-cli\n' ;;
        *) printf '%s\n' "$tool" ;;
      esac
      ;;
    zypper)
      case "$tool" in
        rg) printf 'ripgrep\n' ;;
        node) printf 'nodejs\nnpm\n' ;;
        cc) printf 'gcc\ngcc-c++\nmake\n' ;;
        tree_sitter) printf 'tree-sitter-cli\n' ;;
        *) printf '%s\n' "$tool" ;;
      esac
      ;;
    apk)
      case "$tool" in
        rg) printf 'ripgrep\n' ;;
        node) printf 'nodejs\nnpm\n' ;;
        cc) printf 'build-base\n' ;;
        tree_sitter) printf 'tree-sitter-cli\n' ;;
        *) printf '%s\n' "$tool" ;;
      esac
      ;;
    brew)
      case "$tool" in
        rg) printf 'ripgrep\n' ;;
        node|npm) printf 'node\n' ;;
        cc) printf '\n' ;;
        tree_sitter) printf 'tree-sitter\n' ;;
        *) printf '%s\n' "$tool" ;;
      esac
      ;;
    *)
      printf '\n'
      ;;
  esac
}

tool_installed() {
  local commands="$1"
  local command

  for command in $commands; do
    if command -v "$command" >/dev/null 2>&1; then
      return 0
    fi
  done

  return 1
}

ensure_tool() {
  local tool="$1"
  local commands="$2"
  local display="$3"

  if tool_installed "$commands"; then
    success "$display is already installed."
    return 0
  fi

  info "Installing $display..."

  local packages
  packages="$(packages_for "$PACKAGE_MANAGER" "$tool")"

  if [[ -z "$packages" ]]; then
    warn "Could not determine a package for $display on $PACKAGE_MANAGER."
    return 1
  fi

  local package
  while IFS= read -r package; do
    [[ -z "$package" ]] && continue
    if ! install_package "$package"; then
      warn "Failed to install package '$package' for $display."
      return 1
    fi
  done <<< "$packages"

  if tool_installed "$commands"; then
    success "$display installed successfully."
    return 0
  fi

  if [[ "$tool" == "fd" ]] && command -v fdfind >/dev/null 2>&1; then
    mkdir -p "$HOME/.local/bin"
    ln -sfn "$(command -v fdfind)" "$HOME/.local/bin/fd"
    export PATH="$HOME/.local/bin:$PATH"
    LOCAL_BIN_PATH_ADDED=1
    success "fd installed successfully (linked fdfind to fd)."
    return 0
  fi

  warn "$display was installed, but its command was not found."
  return 1
}

ensure_required_tool() {
  if ! ensure_tool "$1" "$2" "$3"; then
    die "$3 is required but could not be installed automatically."
  fi
}

neovim_version() {
  command -v nvim >/dev/null 2>&1 || return 1

  local line
  line="$(nvim --version 2>/dev/null | head -n 1)" || return 1
  printf '%s\n' "${line#NVIM v}"
}

neovim_version_ok() {
  local version major minor rest
  version="$(neovim_version)" || return 1
  major="${version%%.*}"
  rest="${version#*.}"
  minor="${rest%%.*}"

  [[ "$major" =~ ^[0-9]+$ && "$minor" =~ ^[0-9]+$ ]] || return 1
  (( major > 0 || (major == 0 && minor >= 12) ))
}

install_neovim_release() {
  local os arch asset
  os="$(uname -s)"
  arch="$(uname -m)"

  case "$os:$arch" in
    Linux:x86_64|Linux:amd64) asset="nvim-linux-x86_64.tar.gz" ;;
    Linux:aarch64|Linux:arm64) asset="nvim-linux-arm64.tar.gz" ;;
    Darwin:x86_64) asset="nvim-macos-x86_64.tar.gz" ;;
    Darwin:arm64) asset="nvim-macos-arm64.tar.gz" ;;
    *)
      warn "No prebuilt Neovim release is available for $os/$arch."
      return 1
      ;;
  esac

  local url="https://github.com/neovim/neovim/releases/latest/download/$asset"
  local download_dir="$TMP_DIR/nvim-download"
  local extract_dir="$download_dir/extract"
  local install_dir="$HOME/.local/opt/nvim"

  mkdir -p "$download_dir" "$extract_dir" "$HOME/.local/opt" "$HOME/.local/bin"

  info "Downloading Neovim release ($asset)..."
  if ! curl --fail --location --retry 3 --silent --show-error "$url" --output "$download_dir/$asset"; then
    warn "Failed to download Neovim release."
    return 1
  fi

  if ! tar --extract --gzip --file "$download_dir/$asset" --directory "$extract_dir" --strip-components=1; then
    warn "Failed to extract Neovim release."
    return 1
  fi

  if [[ ! -x "$extract_dir/bin/nvim" ]]; then
    warn "Downloaded Neovim archive did not contain bin/nvim."
    return 1
  fi

  rm -rf "$install_dir"
  mv "$extract_dir" "$install_dir"
  ln -sfn "$install_dir/bin/nvim" "$HOME/.local/bin/nvim"
  export PATH="$HOME/.local/bin:$PATH"
  LOCAL_BIN_PATH_ADDED=1
  hash -r

  if neovim_version_ok; then
    success "Neovim $(neovim_version) installed to $install_dir."
    return 0
  fi

  warn "Neovim installation could not be verified."
  return 1
}

ensure_neovim() {
  if neovim_version_ok; then
    success "Neovim $(neovim_version) is already installed."
    return 0
  fi

  if command -v nvim >/dev/null 2>&1; then
    warn "Neovim $(neovim_version) is older than 0.12. Attempting an upgrade."
  fi

  local packages package
  packages="$(packages_for "$PACKAGE_MANAGER" "nvim")"
  while IFS= read -r package; do
    [[ -z "$package" ]] && continue
    install_package "$package" || true
  done <<< "$packages"

  if neovim_version_ok; then
    success "Neovim $(neovim_version) installed successfully."
    return 0
  fi

  info "Installing Neovim 0.12+ from the official release..."
  if ! install_neovim_release; then
    die "Neovim >= 0.12 is required. Install a newer Neovim and rerun."
  fi
}

has_nerd_font() {
  if command -v fc-list >/dev/null 2>&1; then
    local families
    families="$(fc-list : family 2>/dev/null || true)"
    if grep -Eqi 'Nerd ?Font' <<< "$families"; then
      return 0
    fi
  fi

  local dir match
  for dir in \
    "${XDG_DATA_HOME:-$HOME/.local/share}/fonts" \
    "$HOME/.fonts" \
    "$HOME/Library/Fonts" \
    "/Library/Fonts" \
    "/usr/local/share/fonts" \
    "/usr/share/fonts"; do
    if [[ -d "$dir" ]]; then
      match="$(find "$dir" -maxdepth 3 -type f \( -iname '*nerd*font*' -o -iname '*nerdfont*' \) -print -quit 2>/dev/null || true)"
      if [[ -n "$match" ]]; then
        return 0
      fi
    fi
  done

  return 1
}

install_nerd_font() {
  local font_name="JetBrainsMono Nerd Font"

  if has_nerd_font; then
    success "A Nerd Font is already installed."
    return 0
  fi

  local font_dir
  if [[ "$(uname -s)" == "Darwin" ]]; then
    font_dir="$HOME/Library/Fonts"
  else
    font_dir="${XDG_DATA_HOME:-$HOME/.local/share}/fonts"
  fi

  local target="$font_dir/JetBrainsMonoNerdFont"

  local download_dir="$TMP_DIR/font"
  local url="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"

  mkdir -p "$download_dir"
  info "Downloading $font_name..."

  if ! curl --fail --location --retry 3 --silent --show-error "$url" --output "$download_dir/font.zip"; then
    warn "Failed to download $font_name. Install it manually from https://www.nerdfonts.com/font-downloads."
    return 0
  fi

  if ! unzip -qo "$download_dir/font.zip" -d "$download_dir/extracted"; then
    warn "Failed to extract $font_name. Install it manually from https://www.nerdfonts.com/font-downloads."
    return 0
  fi

  mkdir -p "$target"
  cp -R "$download_dir/extracted/." "$target/"

  if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f "$font_dir" >/dev/null 2>&1 || true
  fi

  success "$font_name installed to $target. Select it in your terminal settings."
}

# Protect existing configurations before making system changes
if [[ -e "$CONFIG_DIR" || -L "$CONFIG_DIR" ]]; then
  if [[ -d "$CONFIG_DIR" ]] &&
     [[ ! -L "$CONFIG_DIR" ]] &&
     [[ -z "$(find "$CONFIG_DIR" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
    rmdir -- "$CONFIG_DIR"
  else
    die "$CONFIG_DIR already exists. Back it up or move it before installing."
  fi
fi

PACKAGE_MANAGER="$(detect_package_manager)"
info "Detected package manager: $PACKAGE_MANAGER"

# Required tools
ensure_required_tool git git "Git"
ensure_required_tool curl curl "curl"
ensure_required_tool tar tar "tar"
ensure_required_tool unzip unzip "unzip"
ensure_required_tool rg rg "ripgrep"

# Neovim 0.12+ (package manager first, official release fallback)
ensure_neovim

# Feature and optional tools
ensure_tool fd "fd fdfind" "fd" || warn "fd was not installed. Telescope file finding may be slower."
ensure_tool node node "Node.js" || warn "Node.js was not installed. Some language servers may be unavailable."
ensure_tool npm npm "npm" || warn "npm was not installed. Some language servers may be unavailable."
ensure_tool cc "cc gcc clang" "C compiler" || warn "A C compiler was not installed. Treesitter parsers may fail to build."
ensure_tool tree_sitter tree-sitter "tree-sitter CLI" || true
ensure_tool lazygit lazygit "Lazygit" || warn "Lazygit was not installed. Git integration will be unavailable (optional)."

if ! command -v tree-sitter >/dev/null 2>&1 && command -v npm >/dev/null 2>&1; then
  info "Installing tree-sitter CLI with npm..."
  mkdir -p "$HOME/.local"
  if npm install --global --prefix "$HOME/.local" tree-sitter-cli >/dev/null 2>&1 &&
     [[ -x "$HOME/.local/bin/tree-sitter" ]]; then
    export PATH="$HOME/.local/bin:$PATH"
    LOCAL_BIN_PATH_ADDED=1
    success "tree-sitter CLI installed successfully."
  else
    warn "tree-sitter CLI was not installed. Treesitter may still work for prebuilt parsers."
  fi
fi

install_nerd_font

if (( LOCAL_BIN_PATH_ADDED == 1 )) && [[ ":$ORIGINAL_PATH:" != *":$HOME/.local/bin:"* ]]; then
  warn "Add \$HOME/.local/bin to your PATH to use user-installed tools."
fi

# Clone NitroVim
mkdir -p "$(dirname "$CONFIG_DIR")"

clone_dir="$TMP_DIR/NitroVim"

info "Cloning NitroVim..."
git clone --quiet "$REPO_URL" "$clone_dir"

[[ -f "$clone_dir/init.lua" ]] ||
  die "Cloned repository does not look like NitroVim."
[[ -d "$clone_dir/.git" ]] ||
  die "Cloned repository does not contain a .git directory."

mv "$clone_dir" "$CONFIG_DIR"

success "NitroVim installed successfully."
printf '\n'

info "Restart your terminal, then start Neovim with: nvim"
info "First launch may download plugins and language servers."
