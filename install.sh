#!/bin/bash
set -euo pipefail

ROOT_DIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
export ROOT_DIR

for lib in "${ROOT_DIR}"/lib/*.sh; do
  source "$lib"
done

prevent_root
check_package stow

packages=("$STOW_DIR"/*/)
packages=("${packages[@]%/}") # Strip trailing slashes

print_header "💾 Backing up existing configs..."
BACKUP_COUNT=0

for pkg in "${packages[@]}"; do
  backup_configs "$pkg"
done

printf 'Backup completed for %s files.\n' "$BACKUP_COUNT"

print_header "📂 Creating config directories..."
missing=()

for dir in "${SHARED_DIRS[@]}"; do
  [[ -d "$dir" ]] || missing+=("$dir")
done

if (( ${#missing[@]} )); then
  mkdir -pv "${missing[@]}"
else
  printf 'All needed directories already exist, skipping.\n'
fi

print_header "🔗 Stowing dotfiles..."

for pkg in "${packages[@]}"; do
  stow -v --dir="${STOW_DIR}" --target="${TARGET_DIR}" "${pkg##*/}"
done

print_header "Done!"
