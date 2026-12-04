[[ -n "${_CONFIG_LOADED:-}" ]] && return || _CONFIG_LOADED=1

TARGET_DIR="$HOME"
BACKUP_DIR="${HOME}/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
PACKAGES="${ROOT_DIR}/packages"

SHARED_DIRS=(
  "${HOME}/.config"
  "${HOME}/.config/autostart"
  "${HOME}/.config/Code"
  "${HOME}/.local"
  "${HOME}/.local/share"
  "${HOME}/.local/share/applications"
  "${HOME}/.local/share/fonts"
  "${HOME}/.local/share/icons"
)

if [[ -t 1 ]]; then
  RED=$'\033[0;91m'
  GREEN=$'\033[0;92m'
  YELLOW=$'\033[0;93m'
  BLUE=$'\033[0;94m'
  MAGENTA=$'\033[0;95m'
  CYAN=$'\033[0;96m'
  WHITE=$'\033[0;97m'

  BOLD_RED=$'\033[1;91m'
  BOLD_GREEN=$'\033[1;92m'
  BOLD_YELLOW=$'\033[1;93m'
  BOLD_BLUE=$'\033[1;94m'
  BOLD_MAGENTA=$'\033[1;95m'
  BOLD_CYAN=$'\033[1;96m'
  BOLD_WHITE=$'\033[1;97m'

  RESET=$'\033[0m'
else
  RED=''
  GREEN=''
  YELLOW=''
  BLUE=''
  MAGENTA=''
  CYAN=''
  WHITE=''

  BOLD_RED=''
  BOLD_GREEN=''
  BOLD_YELLOW=''
  BOLD_BLUE=''
  BOLD_MAGENTA=''
  BOLD_CYAN=''
  BOLD_WHITE=''

  RESET=''
fi
