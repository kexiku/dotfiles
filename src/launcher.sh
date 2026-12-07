#!/bin/bash
set -euo pipefail

for lib in "${ROOT_DIR}"/lib/*.sh; do
  source "$lib"
done

options=(
  "Stow dotfiles"
  # "Update dotfiles repo"
  "Quit"
)

count="${#options[@]}"
cursor=0

draw_menu() {
  clear
  welcome

  for i in "${!options[@]}"; do
    if (( i == cursor )); then
      option_highlighted "${options[i]}"
    else
      option_regular "${options[i]}"
    fi
  done
}

cleanup() {
  tput cnorm # Restore cursor on exit
}

trap cleanup EXIT
run_menu

case "$cursor" in
  0) run stow.sh ;;
  1) exit ;;
esac
