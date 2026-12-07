[[ -n "${_LIB_MENU_LOADED:-}" ]] && return || _LIB_MENU_LOADED=1

run_menu() {
  local mode=single flipped key rest

  # Extract options
  while (( $# )); do
    case "$1" in
      --mode=*) mode="${1#--mode=}"; shift ;;
      --)       shift; break ;;
      *)        break ;;
    esac
  done

  flip_all() {
    [[ "$mode" == multi ]] || return 0
    flipped=$(( 1 - ${flipped:-${initial_state:-0}} ))

    for i in "${!selected[@]}"; do selected[i]=$flipped; done
  }

  flip_current() {
    [[ "$mode" == multi ]] || return 0
    selected[cursor]=$(( 1 - ${selected[cursor]:-0} ))
  }

  tput civis # Hide cursor
  draw_menu

  while true; do
    key=''
    IFS= read -rsn1 key

    # Increase input length if escape sequence typed
    # (need for arrow keys to work)
    if [[ "$key" == $'\e' ]]; then
      rest=''
      read -rsn2 -t 0.1 rest || true
      key+="$rest"
    fi

    case "$key" in
      $'\e[A'|k) cursor=$(( (cursor - 1 + count) % count )) ;;
      $'\e[B'|j) cursor=$(( (cursor + 1) % count )) ;;
      a)         flip_all ;;
      ' ')       flip_current ;;
      '')        break ;; # Enter key
      q)         clear; exit ;;
    esac

    draw_menu
  done

  tput cnorm # Restore cursor
  clear
}
