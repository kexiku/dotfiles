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

draw_menu

while true; do
  key=''
  IFS= read -rsn1 key

  case "$key" in
    $'\e')
      seq=''
      read -rsn2 -t 0.1 seq || true
      case $seq in
        '[A') cursor=$(( (cursor - 1 + count) % count )) ;; # Up arrow escape sequence
        '[B') cursor=$(( (cursor + 1) % count )) ;; # Down arrow escape sequence
      esac
      ;;
    k) cursor=$(( (cursor - 1 + count) % count )) ;;
    j) cursor=$(( (cursor + 1) % count )) ;;
    q) clear; exit ;;
  esac

  if [[ -z "$key" ]]; then # Enter (input string is empty)
    break
  fi

  draw_menu
done

tput cnorm
clear

case "$cursor" in
  0) run stow.sh ;;
  1) exit ;;
esac
