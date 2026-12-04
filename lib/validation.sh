[[ -n "${_VALIDATION_LOADED:-}" ]] && return || _VALIDATION_LOADED=1

source "${ROOT_DIR}/lib/config.sh"
source "${ROOT_DIR}/lib/helpers.sh"

prevent_root() {
  if [[ $EUID -eq 0 ]]; then
    print_error "The script should not be run as root." >&2
    return 1
  fi
}

check_package() {
  if ! command -v "$1" &>/dev/null; then
    print_error "Missing required \"${1}\" package." >&2
    return 1
  fi
}
