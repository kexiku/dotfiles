#!/bin/bash
set -euo pipefail

ROOT_DIR=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
export ROOT_DIR

for lib in "${ROOT_DIR}"/lib/*.sh; do
  source "$lib"
done

prevent_root
check_package stow

echo "💾 Backing up existing configs..."

for pkg in "$PACKAGES"/*/; do
  BACKUP_COUNT=0
  pkg=${pkg%/} # Remove trailing slash

  backup_configs "$pkg"

  [[ "$BACKUP_COUNT" != 0 ]] && continue
  printf 'No config files found for %s, skipping.\n' "${pkg##*/}"
done

printf 'Backup completed for %s files ✓\n' "$BACKUP_COUNT"

echo "📂 Creating required directories..."
mkdir -pv "${SHARED_DIRS[@]}"

echo "🔗 Stowing dotfiles..."

for pkg in "$PACKAGES"/*/; do
  pkg=${pkg%/} # Remove trailing slash

  stow -v --target="${TARGET_DIR}" "$pkg"
done

echo "Done!"
