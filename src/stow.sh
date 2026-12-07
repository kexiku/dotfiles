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
  header "📦 Packages to stow:"
  printf '\n'

  for i in "${!packages[@]}"; do
    local state="${selected[i]}"
    local pkg="${packages[i]##*/}"

    if (( i == cursor )); then
      package_highlighted "$state" "$pkg"
    else
      package_regular "$state" "$pkg"
    fi
  done

  help_stow_menu
}

cleanup() {
  tput cnorm # Restore cursor
}

trap cleanup EXIT

selected_packages=()

while (( ${#selected_packages[@]} == 0 )); do
  run_menu --mode="multi"

  for i in "${!packages[@]}"; do
    (( ${selected[i]} == 1 )) && selected_packages+=("${packages[i]}")
  done
done

header "💾 Backing up existing configs..."
BACKUP_COUNT=0

for pkg in "${selected_packages[@]}"; do
  backup_configs "$pkg"
done

status_backup_completed "$BACKUP_COUNT"

header "📁 Creating config directories..."
missing=()

for dir in "${SHARED_DIRS[@]}"; do
  [[ -d "$dir" ]] || missing+=("$dir")
done

if (( ${#missing[@]} )); then
  mkdir -pv "${missing[@]}"
else
  status_dirs_already_exist
fi

header "🔗 Stowing dotfiles..."

for pkg in "${selected_packages[@]}"; do
  stow -v --dir="${STOW_DIR}" --target="${TARGET_DIR}" "${pkg##*/}"
done

header "Done!"
