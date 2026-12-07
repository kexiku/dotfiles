[[ -n "${_PRINT_LOADED:-}" ]] && return || _PRINT_LOADED=1

source "${ROOT_DIR}/lib/config.sh"

err() {
  printf '%s%s%s\n' "$BOLD_RED" "$1" "$RESET" >&2
}

welcome() {
  printf '%s📂 Kexi'\''s Dotfiles%s\n' "$BOLD_CYAN" "$RESET"
  printf 'What would you like to do?\n\n'
}

option() {
  printf '  %s\n' "$1"
}

selected() {
  printf '  %s❯%s %s%s\n' "$BOLD_CYAN" "$BOLD_WHITE" "$1" "$RESET"
}

header() {
  printf '%s%s%s\n' "$BOLD_WHITE" "$1" "$RESET"
}

status_broken_link_removed() {
  printf '%sRemoved broken symlink:%s %s\n' "$YELLOW" "$RESET" "$1"
}

status_already_linked() {
  printf '%s: Already linked, skipping.\n' "$1"
}

status_backup_created() {
  printf '%sBacked up:%s %s\n' "$GREEN" "$RESET" "$backup"
}
