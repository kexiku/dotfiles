[[ -n "${_LIB_STATUS_LOADED:-}" ]] && return || _LIB_STATUS_LOADED=1

source "${ROOT_DIR}/lib/config.sh"

status_already_linked() {
  printf '%s: Already linked, skipping.\n' "$1"
}

status_backup_completed() {
  printf 'Backup completed for %s files.\n' "$1"
}

status_backup_created() {
  printf '%sBacked up:%s %s\n' "$GREEN" "$RESET" "$1"
}

status_broken_link_removed() {
  printf '%sRemoved broken symlink:%s %s\n' "$YELLOW" "$RESET" "$1"
}

status_dirs_already_exist() {
  printf 'All needed directories already exist, skipping.\n'
}
