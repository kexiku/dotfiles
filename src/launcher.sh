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

tput civis # Hide cursor
trap 'tput cnorm' EXIT # Restore cursor on exit

run_menu

tput cnorm
clear

case "$cursor" in
  0) run sto.sh ;;
  1) exit ;;
esac
