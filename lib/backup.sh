[[ -n "${_LIB_BACKUP_LOADED:-}" ]] && return || _LIB_BACKUP_LOADED=1

source "${ROOT_DIR}/lib/config.sh"
source "${ROOT_DIR}/lib/helpers.sh"
source "${ROOT_DIR}/lib/status.sh"

backup_configs() {
  local entry src rel target parent backup backup_total
  entry="$1"

  while IFS='' read -r src; do
    rel="${src#"$entry"/}"
    target="${TARGET_DIR}/${rel}"
    parent="${target%/*}"

    # Skip if nothing to backup
    [[ -e "$target" || -L "$target" ]] || continue

    # Check for unfolded (=never linked) directories
    is_unfolded "$parent" || continue
    is_unfolded "$target" && continue

    if [[ -L "$target" && ! -e "$target" ]]; then
      rm -- "$target"
      status_broken_link_removed "$target"
      continue
    fi

    if is_same_path "$target" "$src"; then
      status_already_linked "$target"
      continue
    fi

    backup="${BACKUP_DIR}/${entry##*/}/${rel}"

    mkdir -p -- "${backup%/*}"
    mv -- "$target" "$backup"

    backup_total=$(find "$backup" | wc -l)
    BACKUP_COUNT=$(( BACKUP_COUNT + backup_total ))

    status_backup_created "$backup"
  done < <(find "$entry" -mindepth 1)
}
