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

backup_files() {
  local entry src target parent backup
  entry="$1"

  while IFS='' read -r src; do
    target="${src/#"$entry"/"$TARGET_DIR"}"
    parent="${target%/*}"

    # Skip if nothing to backup
    [[ -e "$target" || -L "$target" ]] || continue

    # Check for unfolded (=never linked) directories
    is_unfolded "$parent" || continue
    is_unfolded "$target" && continue

    if [[ -L "$target" && ! -e "$target" ]]; then
      rm -- "$target"
      printf '%sRemoved broken symlink:%s %s\n' "$YELLOW" "$RESET" "$target"
      continue
    fi

    if is_same_path "$target" "$src"; then
      printf '%s: Already linked, skipping.\n' "$target"
      continue
    fi

    backup="${BACKUP_DIR}/${src#"$PACKAGES"/}"

    mkdir -p -- "${backup%/*}"
    mv -- "$target" "$backup" && ((backup_count++))
    printf '%sBacked up:%s %s\n' "$GREEN" "$RESET" "$backup"
  done < <(find "$entry" -mindepth 1)
}

for pkg in "$PACKAGES"/*/; do
  backup_count=0
  pkg=${pkg%/} # Remove trailing slash

  backup_files "$pkg"

  if [[ "$backup_count" == 0 ]]; then
    printf 'No dotfiles found for %s, skipping.\n' "${pkg##*/}"
  fi
done

printf 'Backup completed for %s files ✓\n' "$backup_count"

echo "📂 Creating required directories..."
mkdir -pv "${SHARED_DIRS[@]}"

echo "🔗 Stowing dotfiles..."

for pkg in "$PACKAGES"/*/; do
  pkg=${pkg%/} # Remove trailing slash

  stow -v --target="${TARGET_DIR}" "$pkg"
done

echo "Done!"
