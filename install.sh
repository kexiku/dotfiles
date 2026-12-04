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
