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

selected=0
count="${#options[@]}"

tput civis # Hide cursor
trap 'tput cnorm; clear' EXIT # Restore cursor on exit

while true; do
  clear
  welcome

  for i in "${!options[@]}"; do
    if (( i == selected )); then
      selected "${options[i]}"
    else
      option "${options[i]}"
    fi
  done

  key=''
  IFS= read -rsn1 key

  case $key in
    $'\e')
      seq=''
      read -rsn2 -t 0.1 seq || true
      case $seq in
        '[A') selected=$(( (selected - 1 + count) % count )) ;; # Up arrow escape sequence
        '[B') selected=$(( (selected + 1) % count )) ;; # Down arrow escape sequence
      esac
      ;;
    k) selected=$(( (selected - 1 + count) % count )) ;;
    j) selected=$(( (selected + 1) % count )) ;;
    q) exit ;;
  esac

  if [[ -z $key ]]; then # Enter (input string is empty)
    break
  fi
done

tput cnorm
clear

case "$selected" in
  0) run stow.sh ;;
  1) exit ;;
esac
