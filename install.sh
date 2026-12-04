#!/bin/bash
set -euo pipefail

ROOT_DIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
BACKUP_DIR="${HOME}/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
PACKAGES="${ROOT_DIR}/packages"

SHARED_DIRS=(
  "$HOME"
  "${HOME}/.config"
  "${HOME}/.config/autostart"
  "${HOME}/.config/Code"
  "${HOME}/.local"
  "${HOME}/.local/share"
  "${HOME}/.local/share/applications"
  "${HOME}/.local/share/fonts"
  "${HOME}/.local/share/icons"
)

BOLD_RED=$'\033[1;31m'
BOLD_GREEN=$'\033[1;32m'
BOLD_YELLOW=$'\033[1;33m'
BOLD_BLUE=$'\033[1;34m'
BOLD_MAGENTA=$'\033[1;35m'
BOLD_CYAN=$'\033[1;36m'
RESET=$'\033[0m'

print_error() {
  printf '%sError:%s %s\n' "$BOLD_RED" "$RESET" "$1"
}

prevent_root() {
  if [[ $EUID -eq 0 ]]; then
    print_error "The script should not be run as root." >&2
    return 1
  fi
}

prevent_root

check_package() {
  if ! command -v "$1" &>/dev/null; then
    print_error "Missing required \"${1}\" package." >&2
    return 1
  fi
}

check_package stow

echo "💾 Backing up existing configs..."

is_same_path() {
  [[ "$(realpath -- "$1")" == "$(realpath -- "$2")" ]] || return 1
}

is_shared_dir() {
  local dir

  [[ -d "$1" ]] || return 1

  for dir in "${SHARED_DIRS[@]}"; do
    [[ "$1" == "$dir" ]] && return 1
  done
}

backup_files() {
  local entry source target backup
  entry="$1"

  while IFS='' read -r source; do
    target="${source/#"$entry"/"$HOME"}" # Resolve the target path
    parent="${target%/*}"

    if [[ -e "$target" ]]; then
      if [[ -L "$target" ]]; then
        rm -- "$target" # Remove broken symlinks
        printf '%sRemoved broken symlink:%s %s\n' "$BOLD_YELLOW" "$RESET" "$target"
      fi
      continue
    fi

    is_same_path "$target" "$source" && continue
    is_shared_dir "$target" &&  continue
    ! is_shared_dir "$parent" && continue

    backup="${source/#"$PACKAGES"/"$BACKUP_DIR"}"

    mkdir -p -- "${backup%/*}"
    mv -- "$target" "$backup"
    printf '%sBacked up:%s %s\n' "$BOLD_GREEN" "$RESET" "$backup"
  done < <(find "$entry" -mindepth 1)
}

for entry in "$PACKAGES"/*/; do
  entry=${entry%/} # Remove trailing slash

  backup_files "$entry"
done

echo "📂 Creating required directories..."
mkdir -pv "${SHARED_DIRS[@]}"

echo "🔗 Stowing dotfiles..."

for entry in "$PACKAGES"/*/; do
  entry=${entry%/} # Remove trailing slash

  stow -v "$entry"
done

echo "✅ Done!"
