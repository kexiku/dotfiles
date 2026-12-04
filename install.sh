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
        rm -- "$target"
        printf '%sRemoved broken symlink:%s %s\n' "$YELLOW" "$RESET" "$target"
      fi
      continue
    fi

    if is_same_path "$target" "$source"; then
      printf '%s: Already linked to source, skipping' "$target"
      continue
    fi

    is_target_dir "$parent" || is_shared_dir "$parent" || continue

    if [[ -d "$target" ]]; then
      is_target_dir "$target" && continue
      is_shared_dir "$target" && continue
    fi

    backup="${source/#"$PACKAGES"/"$BACKUP_DIR"}"

    mkdir -p -- "${backup%/*}"
    mv -- "$target" "$backup"
    printf '%sBacked up:%s %s\n' "$GREEN" "$RESET" "$backup"
  done < <(find "$entry" -mindepth 1)
}

for pkg in "$PACKAGES"/*/; do
  pkg=${pkg%/} # Remove trailing slash

  backup_files "$pkg"
done

echo "📂 Creating required directories..."
mkdir -pv "${SHARED_DIRS[@]}"

echo "🔗 Stowing dotfiles..."

for pkg in "$PACKAGES"/*/; do
  pkg=${pkg%/} # Remove trailing slash

  stow -v --target="${TARGET_DIR}" "$pkg"
done

echo "✅ Done!"
