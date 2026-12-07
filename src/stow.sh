#!/bin/bash
set -euo pipefail

for lib in "${ROOT_DIR}"/lib/*.sh; do
  source "$lib"
done

packages=("$STOW_DIR"/*/)
packages=("${packages[@]%/}") # Strip trailing slashes

count="${#packages[@]}"

selected=() # Parallel to "packages" array
initial_state=1 # 1 = selected, 0 = unselected

cursor=0

# Fill the "selected" array with selection markers
for pkg in "${packages[@]}"; do selected+=("$initial_state"); done

draw_menu() {
  clear
  printf 'Select packages to stow: \n\n'

  for i in "${!packages[@]}"; do
    local mark=" "
    local pkg="${packages[i]##*/}"

    (( ${selected[i]} == 1 )) && mark="*"

    if (( i == cursor )); then
      package_highlighted "$mark" "$pkg"
    else
      package_regular "$mark" "$pkg"
    fi
  done
}

tput civis # Hide cursor
trap 'tput cnorm' EXIT # Restore cursor on exit

draw_menu

while true; do
  key=''
  IFS= read -rsn1 key

  # Increase input length if escape sequence found
  # (need for arrow keys to be recognized)
  if [[ "$key" == $'\e' ]]; then
    read -rsn2 -t 0.1 rest || true
    key+="$rest"
  fi

  case "$key" in
    $'\e[A'|k) cursor=$(( ( cursor - 1 + count ) % count )) ;;
    $'\e[B'|j) cursor=$(( ( cursor + 1 ) % count )) ;;
    ' ')       selected[cursor]=$(( 1 - selected[cursor] )) ;; # Flip the selected state
    '')        break ;; # Enter
    q)         clear; exit ;;
  esac

  draw_menu
done

tput cnorm
clear

selected_packages=()

for i in "${!packages[@]}"; do
  (( ${selected[i]} == 1 )) && selected_packages+=("${packages[i]}")
done

header "💾 Backing up existing configs..."
BACKUP_COUNT=0

for pkg in "${selected_packages[@]}"; do
  backup_configs "$pkg"
done

printf 'Backup completed for %s files.\n' "$BACKUP_COUNT"

header "📁 Creating config directories..."
missing=()

for dir in "${SHARED_DIRS[@]}"; do
  [[ -d "$dir" ]] || missing+=("$dir")
done

if (( ${#missing[@]} )); then
  mkdir -pv "${missing[@]}"
else
  status_directories_already_exist
fi

header "🔗 Stowing dotfiles..."

for pkg in "${selected_packages[@]}"; do
  stow -v --dir="${STOW_DIR}" --target="${TARGET_DIR}" "${pkg##*/}"
done

header "Done!"
