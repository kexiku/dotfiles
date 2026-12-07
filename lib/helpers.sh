[[ -n "${_LIB_HELPERS_LOADED:-}" ]] && return || _LIB_HELPERS_LOADED=1

source "${ROOT_DIR}/lib/config.sh"

run() {
  bash "${ROOT_DIR}/src/${1}"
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
