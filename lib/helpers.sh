[[ -n "${_HELPERS_LOADED:-}" ]] && return || _HELPERS_LOADED=1

source "${ROOT_DIR}/lib/config.sh"

print_error() {
  printf '%sError:%s %s\n' "$BOLD_RED" "$RESET" "$1"
}

is_same_path() {
  [[ "$(realpath -- "$1")" == "$(realpath -- "$2")" ]]
}

is_shared_dir() {
  local dir

  [[ -d "$1" ]] || return 1

  for dir in "${SHARED_DIRS[@]}"; do
    [[ "$1" == "$dir" ]] && return 0
  done

  return 1
}
