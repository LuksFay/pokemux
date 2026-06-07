#!/bin/bash
# pokemon_lib.sh - Funciones compartidas para Pokemux

export LC_ALL=C.UTF-8

flush_stdin() {
  read -t 0.1 -n 100 -r -s 2>/dev/null || true
}

exp_bar() {
  local cur=$1 max=$2 w=10
  (( cur > max )) && cur=$max
  (( cur < 0 )) && cur=0
  local fill=$(( cur * w / max ))
  local emp=$(( w - fill ))
  printf "["
  for ((i=0; i<fill; i++)); do printf "\u2588"; done
  for ((i=0; i<emp; i++)); do printf "\u2591"; done
  printf "]"
}

hp_bar() {
  local cur=$1 max=$2 w=20
  (( cur > max )) && cur=$max
  (( cur < 0 )) && cur=0
  local fill=$(( cur * w / max ))
  local emp=$(( w - fill ))
  printf "["
  for ((i=0; i<fill; i++)); do printf "\u2588"; done
  for ((i=0; i<emp; i++)); do printf "\u2591"; done
  printf "] %d/%d" "$cur" "$max"
}

menu_select() {
  local -n _items=$1
  local _selected=0 _key _rest _i _first=1

  (( ${#_items[@]} == 0 )) && return 255

  flush_stdin

  while true; do
    if (( _first == 0 )); then
      for ((_i=0; _i<${#_items[@]}+1; _i++)); do
        echo -ne "\033[A\033[K"
      done
    fi
    _first=0

    echo
    for ((_i=0; _i<${#_items[@]}; _i++)); do
      if (( _i == _selected )); then
        printf "  \033[7m > %s \033[0m\n" "${_items[_i]}"
      else
        printf "    %s\n" "${_items[_i]}"
      fi
    done

    IFS= read -s -n1 _key
    if [[ $_key == $'\x1b' ]]; then
      IFS= read -s -n2 -t 0.05 _rest
      _key+="$_rest"
      case "$_key" in
        $'\x1b[A'|$'\x1bOA') (( _selected > 0 )) && ((_selected--)) ;;
        $'\x1b[B'|$'\x1bOB') (( _selected < ${#_items[@]} - 1 )) && ((_selected++)) ;;
      esac
    elif [[ -z $_key ]]; then
      echo
      return $_selected
    fi
  done
}

get_sprite() {
  krabby name "$(echo "$1" | tr '[:upper:]' '[:lower:]')" 2>/dev/null | tail -n +2
}
