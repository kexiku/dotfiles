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

echo "💾 Backing up existing configs..."

for pkg in "${packages[@]}"; do
  BACKUP_COUNT=0
  backup_configs "$pkg"

  [[ "$BACKUP_COUNT" != 0 ]] && continue
  printf 'No config files found for %s, skipping.\n' "${pkg##*/}"
done

printf 'Backup completed for %s files ✓\n' "$BACKUP_COUNT"

echo "📂 Creating required directories..."
mkdir -pv "$TARGET_DIR" "${SHARED_DIRS[@]}"

echo "🔗 Stowing dotfiles..."

for pkg in "${packages[@]}"; do
  stow -v --dir="${STOW_DIR}" --target="${TARGET_DIR}" "${pkg##*/}"
done

echo "Done!"
