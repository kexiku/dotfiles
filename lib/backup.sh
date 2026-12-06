[[ -n "${_BACKUP_LOADED:-}" ]] && return || _BACKUP_LOADED=1

source "${ROOT_DIR}/lib/config.sh"
source "${ROOT_DIR}/lib/helpers.sh"

backup_configs() {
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
      ((BACKUP_COUNT++)) || true
      continue
    fi

    if is_same_path "$target" "$src"; then
      printf '%s: Already linked, skipping.\n' "$target"
      ((BACKUP_COUNT++)) || true
      continue
    fi

    backup="${BACKUP_DIR}/${src#"$PACKAGES"/}"

    mkdir -p -- "${backup%/*}"
    mv -- "$target" "$backup" && ((++BACKUP_COUNT))
    printf '%sBacked up:%s %s\n' "$GREEN" "$RESET" "$backup"
  done < <(find "$entry" -mindepth 1)
}
