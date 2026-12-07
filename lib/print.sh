[[ -n "${_PRINT_LOADED:-}" ]] && return || _PRINT_LOADED=1

source "${ROOT_DIR}/lib/config.sh"

err() {
  printf '%s%s%s\n' "$BOLD_RED" "$1" "$RESET" >&2
}

welcome() {
  printf '%s📂 Kexi'\''s Dotfiles%s\n' "$BOLD_CYAN" "$RESET"
  printf 'What would you like to do?\n\n'
}

help_stow_menu() {
  printf '\n%sUSAGE:%s\n' "$DIMMED" "$RESET"
  printf '  %sSpace - Select%s\n' "$DIMMED" "$RESET"
  printf '  %sa - Select all%s\n' "$DIMMED" "$RESET"
  printf '  %sq - Exit%s\n' "$DIMMED" "$RESET"
}

option_regular() {
  printf '  %s\n' "$1"
}

option_highlighted() {
  printf '  %s❯%s %s%s\n' "$BOLD_CYAN" "$BOLD_WHITE" "$1" "$RESET"
}

package_regular() {
  local state="$1"
  local pkg="$2"
  local mark=' '

  (( state == 1 )) && mark="*"

  printf '  [%s%s%s] %s\n' "$GREEN" "$mark" "$RESET" "$pkg"
}

package_highlighted() {
  local state="$1"
  local pkg="$2"
  local mark=' '

  (( state == 1 )) && mark="*"

  printf '  %s[%s%s%s] %s%s\n' "$BOLD_WHITE" "$BOLD_GREEN" "$mark" "$BOLD_WHITE" "$pkg" "$RESET"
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

status_dirs_already_exist() {
  printf 'All needed directories already exist, skipping.\n'
}
