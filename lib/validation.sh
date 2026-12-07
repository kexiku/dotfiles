[[ -n "${_LIB_VALIDATION_LOADED:-}" ]] && return || _LIB_VALIDATION_LOADED=1

source "${ROOT_DIR}/lib/config.sh"
source "${ROOT_DIR}/lib/print.sh"

prevent_root() {
  if [[ $EUID -eq 0 ]]; then
    err "The script should not be run as root."
    return 1
  fi
}

check_package() {
  if ! command -v "$1" &>/dev/null; then
    err "Missing required ${1} package."
    return 1
  fi
}
