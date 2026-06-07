#!/bin/bash
# pokemon_select.sh - Centro de operaciones antivirus

source "$HOME/Pokemux/pokemon_lib.sh"

TMPDIR="$HOME/.poke_tmp"
mkdir -p "$TMPDIR"

OAK_ART='
⠀⠀⠀⠀⠀⠀⣀⡀⠀⠀⣀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠘⠯⠙⠛⠛⠉⠛⠛⠛⠲⠤⠤⡀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⢲⣖⠤⠀⣄⣀⠤⠀⠀⠀⠀⠀⠀⠓⡄⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠰⢮⣀⣯⠉⠉⠹⢦⡼⠉⠉⠹⢇⠲⡇⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠿⢷⣥⣄⣦⢠⡄⡀⣠⣤⣾⠾⡃⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⢸⠀⡆⢹⣍⣿⠈⠙⣿⣉⠏⢹⠀⡇⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠙⢿⡇⢀⣛⣃⣀⠀⡄⢀⡸⠋⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⢀⣵⣶⣿⠉⠉⣷⣿⣮⡀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⣠⣦⣟⠋⠀⣤⣿⣿⣉⣉⡠⠇⠈⣦⢄⣀⠀⠀⠀⠀
⠀⠀⠀⠀⣯⣥⡉⢓⢢⡞⠛⢩⣬⣭⣥⣦⣤⠿⠀⠀⢴⠀⠀⠀
⠀⠀⢀⠟⢹⣿⠿⡿⠏⢉⣿⣿⣯⡗⣿⡏⠉⠶⡀⢀⠰⡇⠀⠀
⠀⢠⡼⠤⠼⣿⠦⠃⠘⠛⠛⣻⣿⣿⣽⡇⠀⠶⠀⢸⠀⠓⡄⠀
⠠⡜⠁⠀⠀⢹⣄⠀⠀⠐⣶⣿⣿⡿⣿⡇⠰⠀⠀⢸⠀⠀⡇⠀
⠘⢇⡀⠀⠀⠈⣿⣿⣶⣶⠉⠉⠁⠀⣷⠸⠁⠀⠀⢸⠀⠀⢱⡆
⠀⠀⠙⠛⡟⠛⠷⠟⢻⣧⣤⣀⣠⣤⡟⠀⠀⠀⠀⢸⡁⢠⡜⠃
⠀⠀⠀⡀⢃⣀⠀⠀⢸⣿⣿⣉⣹⣿⣧⡀⠀⣀⠒⠚⣦⠏⠁⠀
⠀⠀⠀⡿⠀⠀⣿⠀⢸⣿⣾⣿⢧⣻⣼⡇⠀⣿⠀⠀⣽⠀⠀⠀
⠀⠀⠀⣟⠀⠀⣿⠀⢸⣯⢿⡟⢻⡷⣾⡇⠀⣿⠀⠀⢾⠀⠀⠀
⠀⠀⠀⣿⠱⠤⠿⠀⣸⣿⠿⡇⢸⣷⣻⡇⠀⠿⠤⠌⣿⠀⠀⠀
⠀⠀⠀⠀⢳⣦⣤⣼⣿⠁⣴⠃⠘⣷⣿⣧⣤⣤⣴⡞⠉⠀⠀⠀
⠀⠀⠀⠀⢸⣿⣽⣏⡁⠀⣿⠀⠀⣿⡷⠿⣍⣉⣹⡇⠀⠀⠀⠀
⠀⠀⠀⠀⣿⡿⠿⢿⡿⠿⣿⠇⠠⣟⣻⣿⡿⠿⢿⣿⠀⠀⠀⠀
⠀⠀⠀⠀⣏⣡⣤⣜⣣⣤⠛⠀⠀⠛⣿⣋⣡⣤⠘⢻⠀⠀⠀⠀
⠀⠀⠀⠀⠈⠉⠉⠉⠁⠀⠀⠀⠀⠀⠀⠉⠉⠉⠉⠁⠀⠀⠀⠀
'

get_sprite() {
  krabby name "$(echo "$1" | tr '[:upper:]' '[:lower:]')" 2>/dev/null | tail -n +2
}

# ─── Team functions ───

load_team() {
  TEAM=()
  while IFS='|' read -r species hp_max atk def spd hp_cur types level exp m1 m2 m3 m4; do
    if [[ -z "$species" ]]; then
      continue
    fi
    : "${level:=5}" "${exp:=0}" "${m1:=tackle}" "${m2:=growl}" "${m3:=scratch}" "${m4:=pound}"
    TEAM+=("$species|$hp_max|$atk|$def|$spd|$hp_cur|$types|$level|$exp|$m1|$m2|$m3|$m4")
  done < "$TMPDIR/team.txt" 2>/dev/null
}

save_team() {
  : > "$TMPDIR/team.txt"
  for entry in "${TEAM[@]}"; do echo "$entry" >> "$TMPDIR/team.txt"; done
}

sync_active_to_files() {
  local species=$1
  for entry in "${TEAM[@]}"; do
    IFS='|' read -r s hp_max atk def spd hp_cur types level exp m1 m2 m3 m4 <<< "$entry"
    if [[ "$s" == "$species" ]]; then
      echo "$s" > "$TMPDIR/player_pokemon.txt"
      echo "$hp_max $atk $def $spd" > "$TMPDIR/player_stats.txt"
      echo "$hp_cur" > "$TMPDIR/player_hp.txt"
      echo "$types" > "$TMPDIR/player_types.txt"
      echo "$level" > "$TMPDIR/player_level.txt"
      echo "$exp" > "$TMPDIR/player_exp.txt"
      echo "$m1|$m2|$m3|$m4" > "$TMPDIR/player_moves.txt"
      return
    fi
  done
}

sync_active_from_files() {
  local species=$(cat "$TMPDIR/player_pokemon.txt" 2>/dev/null)
  local hp_cur=$(cat "$TMPDIR/player_hp.txt" 2>/dev/null)
  local new_exp=$(cat "$TMPDIR/player_exp.txt" 2>/dev/null)
  local new_level=$(cat "$TMPDIR/player_level.txt" 2>/dev/null)
  local new_stats=$(cat "$TMPDIR/player_stats.txt" 2>/dev/null)
  local new_moves=$(cat "$TMPDIR/player_moves.txt" 2>/dev/null)
  [[ -z "$species" || -z "$hp_cur" ]] && return
  for i in "${!TEAM[@]}"; do
    IFS='|' read -r s hp_max atk def spd hp_old types level exp m1 m2 m3 m4 <<< "${TEAM[$i]}"
    if [[ "$s" == "$species" ]]; then
      : "${new_level:=$level}" "${new_exp:=$exp}"
      if [[ -n "$new_stats" ]]; then
        read -r hp_max atk def spd <<< "$new_stats"
      fi
      if [[ -n "$new_moves" ]]; then
        IFS='|' read -r m1 m2 m3 m4 <<< "$new_moves"
      fi
      TEAM[$i]="$s|$hp_max|$atk|$def|$spd|$hp_cur|$types|$new_level|$new_exp|$m1|$m2|$m3|$m4"
      save_team
      return
    fi
  done
}

show_team() {
  if [[ ${#TEAM[@]} -eq 0 ]]; then
    echo "  (vacío)"
  else
    local active=$(cat "$TMPDIR/active.txt" 2>/dev/null)
    for i in "${!TEAM[@]}"; do
      IFS='|' read -r s hp_max atk def spd hp_cur types level exp m1 m2 m3 m4 <<< "${TEAM[$i]}"
      local marker="  "
      [[ "$s" == "$active" ]] && marker="▶ "
      local status=""
      (( hp_cur <= 0 )) && status=" 💀"
      echo "═══════════ ${marker}${s}${status} ═══════════"
      local sprite
      sprite=$(get_sprite "$s" 2>/dev/null)
      if [[ -n "$sprite" ]]; then
        printf '%s\n' "$sprite"
      fi
      local exp_next=$(( level * 50 ))
      printf "    Nv.%d  EXP: %s %d/%d\n" "$level" "$(exp_bar "$exp" "$exp_next")" "$exp" "$exp_next"
      printf "    Tipo: %s\n" "$types"
      printf "    HP:   %s\n" "$(hp_bar "$hp_cur" "$hp_max")"
      printf "    ATK: %d  DEF: %d  SPD: %d\n" "$atk" "$def" "$spd"
      echo
    done
  fi
}

show_inventory() {
  if [[ -f "$TMPDIR/inventory.txt" ]]; then
    echo "📦 Mochila:"
    while IFS=':' read -r item qty; do
      echo "   $item x$qty"
    done < "$TMPDIR/inventory.txt"
  fi
}

# ─── Start ──────────────────────────────────

bash "$HOME/Pokemux/pokemon_banner.sh"

# ─── Check state ────────────────────────────

if [[ ! -f "$TMPDIR/team.txt" ]]; then
  bash "$HOME/Pokemux/pokemon_oak_intro.sh" || exit 0
else
  clear
  echo "═══════════ PARTIDA GUARDADA ═══════════"
  echo "  Se encontraron datos de progreso."
  echo
  opciones_continuar=("Continuar partida" "Nueva partida (borrar todo)")
  menu_select opciones_continuar
  case $? in
    0)
      echo "▶ Cargando partida guardada..."
      sleep 0.5
      ;;
    1)
      echo "🗑️  Borrando datos guardados..."
      rm -f "$TMPDIR/team.txt" "$TMPDIR/active.txt" \
            "$TMPDIR/inventory.txt" "$TMPDIR/captured.txt" \
            "$TMPDIR/player_pokemon.txt" "$TMPDIR/player_hp.txt" \
            "$TMPDIR/player_stats.txt" "$TMPDIR/player_types.txt"
      bash "$HOME/Pokemux/pokemon_oak_intro.sh" || exit 0
      ;;
  esac
fi

# ─── Main loop ──────────────────────────────

while true; do
  load_team

  # Check if all fainted
  all_fainted=1
  for entry in "${TEAM[@]}"; do
    IFS='|' read -r s hp_max atk def spd hp_cur types level exp m1 m2 m3 m4 <<< "$entry"
    (( hp_cur > 0 )) && all_fainted=0
  done

  if (( all_fainted )); then
    echo
    echo "☠️  Todo tu equipo está debilitado."
    echo "Los virus-Pokémon ganaron terreno..."
    sleep 1.5
    rm -f "$TMPDIR/team.txt" "$TMPDIR/active.txt" \
          "$TMPDIR/inventory.txt" "$TMPDIR/captured.txt"
    bash "$HOME/Pokemux/pokemon_oak_intro.sh" || exit 0
    continue
  fi

  # Auto-switch active if current is fainted or missing
  active=$(cat "$TMPDIR/active.txt" 2>/dev/null)
  fainted=0
  if [[ -z "$active" ]]; then
    fainted=1
  else
    for entry in "${TEAM[@]}"; do
      IFS='|' read -r s hp_max atk def spd hp_cur types level exp m1 m2 m3 m4 <<< "$entry"
      if [[ "$s" == "$active" ]]; then
        (( hp_cur <= 0 )) && fainted=1
        break
      fi
    done
  fi
  if (( fainted )); then
    for entry in "${TEAM[@]}"; do
      IFS='|' read -r s hp_max atk def spd hp_cur types level exp m1 m2 m3 m4 <<< "$entry"
      if (( hp_cur > 0 )); then
        active="$s"
        echo "$s" > "$TMPDIR/active.txt"
        echo "🔄 Cambiando a $s..."
        sleep 1
        break
      fi
    done
  fi

  # Sync active to files on first load (so Oak doesn't say "débiles")
  if [[ ! -f "$TMPDIR/player_hp.txt" ]] && [[ -n "$active" ]]; then
    sync_active_to_files "$active"
  fi

  # Auto mode flag
  AUTO_ACTIVE=0
  [[ -f "$TMPDIR/auto_mode.txt" ]] && AUTO_ACTIVE=$(cat "$TMPDIR/auto_mode.txt")

  clear

  echo "══════════ CENTRO DE OPERACIONES ══════════"
  echo
  while IFS= read -r linea; do
    echo "$linea"
  done <<< "$OAK_ART"
  echo
  printf "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
  echo

  active_name=$(cat "$TMPDIR/active.txt" 2>/dev/null)
  active_hp=$(cat "$TMPDIR/player_hp.txt" 2>/dev/null)
  if [[ -n "$active_name" && -n "$active_hp" && "$active_hp" -gt 0 ]]; then
    echo "Profesor Oak: \"$active_name está en buena forma, entrenador.\""
  else
    echo "Profesor Oak: \"Revisá tu equipo, algunos están débiles.\""
  fi
  echo
  printf "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"

  show_team
  show_inventory
  echo

  echo "Profesor Oak: \"¿Qué deseas hacer?\""
  auto_label="Auto: ON"
  (( AUTO_ACTIVE == 0 )) && auto_label="Auto: OFF"
  opciones=("Buscar combate" "Descansar (curar equipo)" "Usar Poción" "$auto_label" "Salir")
  menu_select opciones
  sel=$?

  GO_BATTLE=0

  case $sel in
    0) GO_BATTLE=1 ;;
    1)
      for i in "${!TEAM[@]}"; do
        IFS='|' read -r s hp_max atk def spd hp_cur types level exp m1 m2 m3 m4 <<< "${TEAM[$i]}"
        TEAM[$i]="$s|$hp_max|$atk|$def|$spd|$hp_max|$types|$level|$exp|$m1|$m2|$m3|$m4"
      done
      save_team
      cur_active=$(cat "$TMPDIR/active.txt" 2>/dev/null)
      for entry in "${TEAM[@]}"; do
        IFS='|' read -r s hp_max atk def spd hp_cur types <<< "$entry"
        if [[ "$s" == "$cur_active" ]]; then
          echo "$hp_cur" > "$TMPDIR/player_hp.txt"
          break
        fi
      done
      echo "✨ ¡Equipo restaurado! Los antivirus están listos."
      sleep 1.5
      (( AUTO_ACTIVE )) && GO_BATTLE=1
      ;;
    2)
      load_team
      potions=0
      while IFS=':' read -r item qty; do
        [[ "$item" == "potion" ]] && potions=$qty
      done < "$TMPDIR/inventory.txt" 2>/dev/null
      if (( potions > 0 )); then
        echo
        echo "Elegí a quién curar:"
        choices=()
        for entry in "${TEAM[@]}"; do
          IFS='|' read -r s hp_max atk def spd hp_cur types level exp m1 m2 m3 m4 <<< "$entry"
          choices+=("$s (HP: $hp_cur/$hp_max)")
        done
        choices+=("Volver")
        menu_select choices
        sel2=$?
        if (( sel2 < ${#choices[@]} - 1 )); then
          species="${choices[$sel2]%% (*}"
          for i in "${!TEAM[@]}"; do
            IFS='|' read -r s hp_max atk def spd hp_cur types level exp m1 m2 m3 m4 <<< "${TEAM[$i]}"
            if [[ "$s" == "$species" ]]; then
              heal=20
              old=$hp_cur
              hp_cur=$(( hp_cur + heal ))
              (( hp_cur > hp_max )) && hp_cur=$hp_max
              healed=$(( hp_cur - old ))
              TEAM[$i]="$s|$hp_max|$atk|$def|$spd|$hp_cur|$types|$level|$exp|$m1|$m2|$m3|$m4"
              save_team
              tmp=$(mktemp)
              while IFS=':' read -r item qty; do
                if [[ "$item" == "potion" ]]; then
                  qty=$((qty - 1))
                  (( qty > 0 )) && echo "$item:$qty" >> "$tmp"
                else
                  echo "$item:$qty" >> "$tmp"
                fi
              done < "$TMPDIR/inventory.txt"
              mv "$tmp" "$TMPDIR/inventory.txt"
              echo "🩹 ¡$s recuperó $healed HP!"
              if [[ "$s" == "$(cat "$TMPDIR/active.txt" 2>/dev/null)" ]]; then
                echo "$hp_cur" > "$TMPDIR/player_hp.txt"
              fi
              sleep 1.5
              break
            fi
          done
        fi
      else
        echo "No tenés Pociones."
        sleep 1
      fi
      (( AUTO_ACTIVE )) && GO_BATTLE=1
      ;;
    3)
      AUTO_ACTIVE=$(( 1 - AUTO_ACTIVE ))
      echo "$AUTO_ACTIVE" > "$TMPDIR/auto_mode.txt"
      if (( AUTO_ACTIVE == 0 )); then
        rm -f "$TMPDIR/auto_capture.txt"
      fi
      sleep 0.5
      continue
      ;;
    4)
      echo "👋 Sistema protegido por ahora. ¡Hasta la próxima!"
      exit 0
      ;;
  esac

  if (( GO_BATTLE == 0 )); then
    continue
  fi

  # ─── Battle ───
  sync_active_to_files "$active"

  echo "🔍 Escaneando el sistema en busca de virus..."
  sleep 0.5
  RIVAL_OUTPUT=$(krabby random 2>/dev/null)
  RIVAL_NAME=$(echo "$RIVAL_OUTPUT" | head -1)
  RIVAL_SPRITE=$(echo "$RIVAL_OUTPUT" | tail -n +2)
  echo "⚠️  Virus detectado:"
  echo
  printf '%s\n' "$RIVAL_SPRITE"
  echo
  echo "   ─── $RIVAL_NAME ───"
  echo
  echo "════════════════════════════════════════════"
  echo " 🛡️  $active vs ☠️  $RIVAL_NAME"
  echo "════════════════════════════════════════════"
  echo "$RIVAL_NAME" > "$TMPDIR/pokemon2.txt"

  sleep 0.4

  bash "$HOME/Pokemux/pokemon_battle.sh"

  sync_active_from_files

  if [[ -f "$TMPDIR/captured.txt" ]]; then
    read -r line < "$TMPDIR/captured.txt"
    echo "🎯 ¡$RIVAL_NAME se unió a tu equipo!"
    TEAM+=("$line")
    save_team
    rm -f "$TMPDIR/captured.txt"
    sleep 1.5
  fi
  if [[ -f "$TMPDIR/levelup_info.txt" ]]; then
    cat "$TMPDIR/levelup_info.txt"
    rm -f "$TMPDIR/levelup_info.txt"
    sleep 0.5
  fi
done
