[[ -n "${_HELPERS_LOADED:-}" ]] && return || _HELPERS_LOADED=1

source "${ROOT_DIR}/lib/config.sh"

run() {
  bash "${ROOT_DIR}/src/${1}"
}

print_error() {
  printf '%s%s%s\n' "$BOLD_RED" "$1" "$RESET" >&2
}

print_header() {
  printf '%s%s%s\n' "$BOLD_WHITE" "$1" "$RESET"
}

print_option() {
  printf '  %s\n' "$1"
}

print_selected() {
  printf '  %s❯%s %s%s\n' "$BOLD_CYAN" "$BOLD_WHITE" "$1" "$RESET"
}

is_same_path() {
  [[ "$(realpath -- "$1")" == "$(realpath -- "$2")" ]]
}

is_target_dir() {
  [[ "$1" == "$TARGET_DIR" ]]
}

is_shared_dir() {
  local dir

  for dir in "${SHARED_DIRS[@]}"; do
    [[ "$1" == "$dir" ]] && return 0
  done

  return 1
}

is_unfolded() {
  [[ ! -d "$1" ]] && return 1
  is_target_dir "$1" || is_shared_dir "$1"
}
