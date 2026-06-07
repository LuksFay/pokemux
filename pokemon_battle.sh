#!/bin/bash
source "$HOME/Pokemux/pokemon_lib.sh"

TMPDIR="$HOME/.poke_tmp"

for cmd in curl jq; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "Error: $cmd no está instalado. Instalalo con: pkg install $cmd"
    exit 1
  fi
done

for f in "$TMPDIR/player_pokemon.txt" "$TMPDIR/player_stats.txt" "$TMPDIR/player_hp.txt" "$TMPDIR/player_types.txt" "$TMPDIR/pokemon2.txt"; do
  if [[ ! -f "$f" ]]; then
    echo "Ejecutá pokemon_select.sh primero."
    exit 1
  fi
done

# ─── Inventory functions ───

load_inventory() {
  INV=()
  while IFS=':' read -r name count; do
    [[ -n "$name" ]] && INV+=("$name:$count")
  done < "$TMPDIR/inventory.txt" 2>/dev/null
}

save_inventory() {
  : > "$TMPDIR/inventory.txt"
  for entry in "${INV[@]}"; do echo "$entry" >> "$TMPDIR/inventory.txt"; done
}

get_item_count() {
  local name=$1
  for entry in "${INV[@]}"; do
    IFS=':' read -r iname icount <<< "$entry"
    [[ "$iname" == "$name" ]] && echo "$icount" && return
  done
  echo "0"
}

remove_item() {
  local name=$1 count=${2:-1}
  local new_inv=()
  for entry in "${INV[@]}"; do
    IFS=':' read -r iname icount <<< "$entry"
    if [[ "$iname" == "$name" ]]; then
      icount=$((icount - count))
      (( icount > 0 )) && new_inv+=("$iname:$icount")
    else
      new_inv+=("$entry")
    fi
  done
  INV=("${new_inv[@]}")
  save_inventory
}

add_item() {
  local name=$1 count=${2:-1}
  local found=0
  for i in "${!INV[@]}"; do
    IFS=':' read -r iname icount <<< "${INV[$i]}"
    if [[ "$iname" == "$name" ]]; then
      icount=$((icount + count))
      INV[$i]="$iname:$icount"
      found=1
      break
    fi
  done
  (( found == 0 )) && INV+=("$name:$count")
  save_inventory
}

# ─── Load player data ───

P1=$(cat "$TMPDIR/player_pokemon.txt")
P2=$(cat "$TMPDIR/pokemon2.txt")

read -r HP1_MAX ATK1 DEF1 SPD1 < "$TMPDIR/player_stats.txt"
HP1=$(cat "$TMPDIR/player_hp.txt")
TYPE1=$(cat "$TMPDIR/player_types.txt")
LEVEL1=$(cat "$TMPDIR/player_level.txt" 2>/dev/null)
EXP1=$(cat "$TMPDIR/player_exp.txt" 2>/dev/null)
: "${LEVEL1:=5}" "${EXP1:=0}"

# ─── Auto mode ───

AUTO_MODE=0
AUTO_CAPTURE=0
[[ -f "$TMPDIR/auto_mode.txt" ]] && AUTO_MODE=$(cat "$TMPDIR/auto_mode.txt")
[[ -f "$TMPDIR/auto_capture.txt" ]] && AUTO_CAPTURE=$(cat "$TMPDIR/auto_capture.txt")
if (( AUTO_MODE )) && [[ ! -f "$TMPDIR/auto_capture.txt" ]]; then
  clear
  echo "══════════ AUTO-BATALLA ══════════"
  echo "  Modo automático activado."
  echo
  echo "  ¿Querés intentar capturar al"
  echo "  Pokémon enemigo cuando esté débil?"
  echo
  opciones_cap=("Sí, capturar cuando pueda" "No, solo combatir")
  menu_select opciones_cap
  case $? in
    0) AUTO_CAPTURE=1 ;;
    1) AUTO_CAPTURE=0 ;;
  esac
  echo "$AUTO_CAPTURE" > "$TMPDIR/auto_capture.txt"
fi

# ─── API functions ───

fetch_pokemon() {
  curl -s --max-time 10 "https://pokeapi.co/api/v2/pokemon/$(echo "$1" | tr '[:upper:]' '[:lower:]')"
}

fetch_move() {
  curl -s --max-time 5 "https://pokeapi.co/api/v2/move/$(echo "$1" | tr '[:upper:]' '[:lower:]')"
}

fetch_base_stats() {
  local data=$1
  local hp=$(echo "$data" | jq '.stats[] | select(.stat.name=="hp") | .base_stat // 50')
  local atk=$(echo "$data" | jq '.stats[] | select(.stat.name=="attack") | .base_stat // 50')
  local def=$(echo "$data" | jq '.stats[] | select(.stat.name=="defense") | .base_stat // 50')
  local spd=$(echo "$data" | jq '.stats[] | select(.stat.name=="speed") | .base_stat // 50')
  echo "$hp $atk $def $spd"
}

get_types() {
  local data=$1
  echo "$data" | jq -r '.types[].type.name' 2>/dev/null | paste -sd/
}

get_move_details() {
  local move=$1
  local mdata
  mdata=$(fetch_move "$move")
  [[ -z "$mdata" ]] && mdata='{"power":40,"accuracy":100,"type":{"name":"normal"}}'
  local power=$(echo "$mdata" | jq '.power // 0')
  local acc=$(echo "$mdata" | jq '.accuracy // 0')
  local mtype=$(echo "$mdata" | jq -r '.type.name // "normal"')
  [[ "$acc" == "null" || -z "$acc" ]] && acc=100
  [[ "$power" == "null" || -z "$power" || "$power" -eq 0 ]] && power=40
  echo "$move|$power|$acc|$mtype"
}

get_moves_random() {
  local data=$1
  local all=($(echo "$data" | jq -r '.moves[].move.name' 2>/dev/null))
  if [[ ${#all[@]} -eq 0 ]]; then
    all=("tackle" "scratch" "pound" "quick-attack")
  fi
  local sel=($(shuf -e "${all[@]}" -n 4))
  for move in "${sel[@]}"; do
    get_move_details "$move"
  done
}

# ─── Load moves ───

if [[ -f "$TMPDIR/player_moves.txt" ]]; then
  IFS='|' read -r M1 M2 M3 M4 < "$TMPDIR/player_moves.txt"
  MOVES1=()
  for mname in "$M1" "$M2" "$M3" "$M4"; do
    [[ -n "$mname" ]] && MOVES1+=("$(get_move_details "$mname")")
  done
fi
if [[ ${#MOVES1[@]} -lt 4 ]]; then
  DATA1=$(fetch_pokemon "$P1")
  mapfile -t MOVES1 < <(get_moves_random "$DATA1")
fi

DATA2=$(fetch_pokemon "$P2")
if [[ -z "$DATA2" || "$(echo "$DATA2" | jq -r '.id // 0')" == "0" ]]; then
  echo
  echo "════════════════════════════════════════════"
  echo "  El Pokémon salvaje ($P2) huyó antes"
  echo "  de que pudieras verlo... 🌫️"
  echo "════════════════════════════════════════════"
  echo
  save_battle_results
  echo "Combate finalizado."
  exit 0
fi
read -r BHP2 BATK2 BDEF2 BSPD2 <<< "$(fetch_base_stats "$DATA2")"
TYPE2=$(get_types "$DATA2")
LEVEL2=$(( LEVEL1 + RANDOM % 7 - 2 ))
(( LEVEL2 < 1 )) && LEVEL2=1
LEVEL2=$(( LEVEL2 + RANDOM % 3 ))
HP2=$(( BHP2 + LEVEL2 * 2 ))
ATK2=$(( BATK2 + LEVEL2 ))
DEF2=$(( BDEF2 + LEVEL2 ))
SPD2=$(( BSPD2 + LEVEL2 ))
HP2_MAX=$HP2

mapfile -t MOVES2 < <(get_moves_random "$DATA2")

load_inventory

echo
echo "================== COMBATE =================="
echo "$P1 (Nv.$LEVEL1) [$TYPE1] vs $P2 (Nv.$LEVEL2) [$TYPE2]"
echo "============================================="

# ─── Combat functions ───

execute_player_move() {
  local move=$1 power=$2 acc=$3 mtype=$4
  local msg="Tu $P1 (Nv.$LEVEL1) usa [$move] ($mtype)!"

  if (( RANDOM % 100 >= acc )); then
    msg+=$'\n'"  ¡Pero falló!"
    draw_scene "$msg"
    sleep 0.8
    return
  fi

  local dmg=$(calc_damage "$LEVEL1" "$power" "$ATK1" "$DEF2")
  local mult=100
  if has_type "$TYPE1" "$mtype"; then
    mult=$(( mult * 150 / 100 ))
  fi
  if (( RANDOM % 16 == 0 )); then
    mult=$(( mult * 150 / 100 ))
    msg+=$'\n'"  ¡Golpe crítico!"
  fi
  dmg=$(( dmg * mult / 100 ))
  (( dmg < 1 )) && dmg=1

  HP2=$(( HP2 - dmg ))
  (( HP2 < 0 )) && HP2=0

  msg+=$'\n'"  Causó $dmg de daño!"
  draw_scene "$msg"
  sleep 1
}

enemy_turn() {
  if [[ ${#MOVES2[@]} -eq 0 ]]; then
    local move="placaje" power=40 acc=100 mtype="normal"
  else
    local idx=$(( RANDOM % ${#MOVES2[@]} ))
    IFS='|' read -r move power acc mtype <<< "${MOVES2[$idx]}"
  fi

  local msg="Rival $P2 (Nv.$LEVEL2) usa [$move] ($mtype)!"

  if (( RANDOM % 100 >= acc )); then
    msg+=$'\n'"  ¡Pero falló!"
    draw_scene "$msg"
    sleep 0.8
    return
  fi

  local dmg=$(calc_damage "$LEVEL2" "$power" "$ATK2" "$DEF1")
  local mult=100
  if has_type "$TYPE2" "$mtype"; then
    mult=$(( mult * 150 / 100 ))
  fi
  if (( RANDOM % 16 == 0 )); then
    mult=$(( mult * 150 / 100 ))
    msg+=$'\n'"  ¡Golpe crítico!"
  fi
  dmg=$(( dmg * mult / 100 ))
  (( dmg < 1 )) && dmg=1

  HP1=$(( HP1 - dmg ))
  (( HP1 < 0 )) && HP1=0

  msg+=$'\n'"  Causó $dmg de daño!"
  draw_scene "$msg"
  sleep 1
}

has_type() {
  local types_list=$1 move_type=$2
  [[ "$types_list" == *"$move_type"* ]]
}

calc_damage() {
  local level=$1 power=$2 atk=$3 def=$4
  (( def == 0 )) && def=1
  local base=$(( (2 * level / 5 + 2) * power * atk / def / 50 + 2 ))
  (( base < 1 )) && base=1
  local rand=$(( RANDOM % 16 + 85 ))
  echo $(( base * rand / 100 ))
}

draw_scene() {
  clear
  local msg="${1:-}"
  local exp_next=$(( LEVEL1 * 50 ))
  echo "═════════════════════ COMBATE ═════════════════════"
  echo "  $P1 (Nv.$LEVEL1) [$TYPE1]  vs  $P2 (Nv.$LEVEL2) [$TYPE2]"
  echo "────────────────────────────────────────────────────"
  local s1=$(get_sprite "$P1" 2>/dev/null)
  local s2=$(get_sprite "$P2" 2>/dev/null)
  [[ -n "$s1" ]] && echo "$s1"
  echo
  echo "  $P1  Nv.$LEVEL1  EXP: $(exp_bar $EXP1 $exp_next)"
  echo "  HP: $(hp_bar $HP1 $HP1_MAX)"
  echo
  [[ -n "$s2" ]] && echo "$s2"
  echo
  echo "  $P2  Nv.$LEVEL2"
  echo "  HP: $(hp_bar $HP2 $HP2_MAX)"
  echo "────────────────────────────────────────────────────"
  if [[ -n "$msg" ]]; then
    echo "$msg"
    echo "────────────────────────────────────────────────────"
  fi
}

player_attack() {
  if [[ ${#MOVES1[@]} -eq 0 ]]; then
    draw_scene "No tienes movimientos válidos. Usas Placaje!"
    sleep 0.5
    execute_player_move "placaje" 40 100 "normal"
    return 0
  fi

  while true; do
    draw_scene
    local move_names=()
    for move in "${MOVES1[@]}"; do
      IFS='|' read -r mname mpower macc mtype <<< "$move"
      move_names+=("$mname  ($mtype - $mpower)")
    done
    move_names+=("Volver")

    menu_select move_names
    local sel=$?

    if (( sel == ${#MOVES1[@]} )); then
      return 1
    fi

    IFS='|' read -r move power acc mtype <<< "${MOVES1[$sel]}"
    execute_player_move "$move" "$power" "$acc" "$mtype"
    return 0
  done
}

player_item() {
  load_inventory
  local potions=$(get_item_count "potion")

  if (( potions == 0 )); then
    echo "No tienes Pociones."
    sleep 1
    return 1
  fi

  draw_scene
  local items=("Poción x$potions (recupera 20 HP)" "Volver")
  menu_select items

  case $? in
    0)
      local heal=20
      local old_hp=$HP1
      HP1=$(( HP1 + heal ))
      (( HP1 > HP1_MAX )) && HP1=$HP1_MAX
      local healed=$(( HP1 - old_hp ))
      remove_item "potion" 1
      draw_scene "¡Usaste una Poción! $P1 recuperó $healed HP."
      return 0
      ;;
    1) return 1 ;;
  esac
}

player_capture() {
  load_inventory
  local pokeballs=$(get_item_count "pokeball")

  if (( pokeballs == 0 )); then
    echo "No tienes Pokébolas."
    sleep 1
    return
  fi

  remove_item "pokeball" 1

  draw_scene "¡Lanzaste una Pokébola!"
  sleep 0.5
  draw_scene "¡Lanzaste una Pokébola!"$'\n'"..."
  sleep 0.5

  local catch_chance=$(( (HP2_MAX - HP2) * 60 / HP2_MAX + 10 ))
  (( catch_chance < 5 )) && catch_chance=5
  (( catch_chance > 95 )) && catch_chance=95

  if (( RANDOM % 100 < catch_chance )); then
    draw_scene "¡$P2 fue capturado! 🎉"
    local cap_moves=($(echo "$DATA2" | jq -r '.moves[].move.name' 2>/dev/null))
    if [[ ${#cap_moves[@]} -eq 0 ]]; then
      cap_moves=("tackle" "scratch" "pound" "quick-attack")
    fi
    local cap_sel=($(shuf -e "${cap_moves[@]}" -n 4 2>/dev/null))
    if [[ ${#cap_sel[@]} -lt 4 ]]; then
      cap_sel=("tackle" "growl" "scratch" "pound")
    fi
    echo "$P2|$HP2_MAX|$ATK2|$DEF2|$SPD2|$HP2|$TYPE2|$LEVEL2|0|${cap_sel[0]}|${cap_sel[1]}|${cap_sel[2]}|${cap_sel[3]}" > "$TMPDIR/captured.txt"
    CAPTURED=1
  else
    draw_scene "Oh no! $P2 escapó! 😤"
  fi
  sleep 1
}

player_turn() {
  if (( AUTO_MODE )); then
    if (( AUTO_CAPTURE && HP2 * 100 / HP2_MAX < 30 )); then
      if (( $(get_item_count "pokeball") > 0 )); then
        player_capture
        return 0
      fi
    fi
    local idx=$(( RANDOM % ${#MOVES1[@]} ))
    IFS='|' read -r move power acc mtype <<< "${MOVES1[$idx]}"
    execute_player_move "$move" "$power" "$acc" "$mtype"
    return 0
  fi

  while true; do
    draw_scene
    local actions=("Ataque" "Ítem" "Pokébola")
    menu_select actions
    case $? in
      0) player_attack && return 0 ;;
      1) player_item && return 0 ;;
      2) player_capture; return 0 ;;
    esac
  done
}

# ─── Level up functions ───

check_learnable_moves() {
  local data=$1 species=$2 level=$3
  echo "$data" | jq -r --argjson lvl "$level" '
    .moves[] | select(.version_group_details[] |
      .move_learn_method.name == "level-up" and
      .level_learned_at == $lvl
    ) | .move.name
  ' 2>/dev/null
}

handle_level_up() {
  local old_level=$(( LEVEL1 - 1 ))
  local old_hp_max=$HP1_MAX

  # Re-fetch base stats for accurate scaling
  local pdata
  pdata=$(fetch_pokemon "$P1")
  read -r BHP1 BATK1 BDEF1 BSPD1 <<< "$(fetch_base_stats "$pdata")"

  HP1_MAX=$(( BHP1 + LEVEL1 * 2 ))
  ATK1=$(( BATK1 + LEVEL1 ))
  DEF1=$(( BDEF1 + LEVEL1 ))
  SPD1=$(( BSPD1 + LEVEL1 ))
  HP1=$HP1_MAX

  echo "══════════════ SUBIDA DE NIVEL ══════════════"
  echo "  ¡$P1 subió a Nv.$LEVEL1!"
  echo "  HP: $old_hp_max → $HP1_MAX  (+$(( HP1_MAX - old_hp_max )))"
  echo
  sleep 1

  # Check for new learnable moves
  local new_moves
  new_moves=$(check_learnable_moves "$pdata" "$P1" "$LEVEL1")
  if [[ -n "$new_moves" ]]; then
    while IFS= read -r new_move; do
      [[ -z "$new_move" ]] && continue
      local known=0
      for mv in "$M1" "$M2" "$M3" "$M4"; do
        [[ "$mv" == "$new_move" ]] && known=1 && break
      done
      (( known )) && continue

      echo "  🎯 ¡$P1 puede aprender [$new_move]!"
      local mdetail
      mdetail=$(get_move_details "$new_move")
      IFS='|' read -r _ mpower macc mtype <<< "$mdetail"
      echo "     Tipo: $mtype  Poder: $mpower  Precisión: $macc%"
      echo
      echo "  ¿Reemplazar algún movimiento?"
      local replace_opts=()
      local rmi
      for rmi in "$M1" "$M2" "$M3" "$M4"; do
        replace_opts+=("Reemplazar: $rmi")
      done
      replace_opts+=("No aprender")

      menu_select replace_opts
      local rsel=$?
      if (( rsel < 4 )); then
        local idx=0
        local new_moves_arr=("$M1" "$M2" "$M3" "$M4")
        local old_move="${new_moves_arr[$rsel]}"
        new_moves_arr[$rsel]="$new_move"
        M1="${new_moves_arr[0]}"
        M2="${new_moves_arr[1]}"
        M3="${new_moves_arr[2]}"
        M4="${new_moves_arr[3]}"
        echo "  ✅ $P1 olvidó [$old_move] y aprendió [$new_move]!"
        sleep 1
      else
        echo "  Omitido."
        sleep 0.5
      fi
      echo
    done <<< "$new_moves"
  fi

  echo "════════════════════════════════════════════"
  sleep 1
}

# ─── Save after battle ───

save_battle_results() {
  echo "$HP1" > "$TMPDIR/player_hp.txt"
  echo "$LEVEL1" > "$TMPDIR/player_level.txt"
  echo "$EXP1" > "$TMPDIR/player_exp.txt"
  echo "$HP1_MAX $ATK1 $DEF1 $SPD1" > "$TMPDIR/player_stats.txt"
  echo "$M1|$M2|$M3|$M4" > "$TMPDIR/player_moves.txt"
}

# ─── Battle loop ───

CAPTURED=0
turn=1

while (( HP1 > 0 && HP2 > 0 && CAPTURED == 0 )); do
  if (( SPD1 >= SPD2 )); then
    player_turn
    (( HP2 <= 0 || CAPTURED == 1 )) && break
    enemy_turn
  else
    enemy_turn
    (( HP1 <= 0 )) && break
    player_turn
    (( HP2 <= 0 || CAPTURED == 1 )) && break
  fi

  ((turn++))
done

# ─── Battle end ───

echo
echo "============================================="

if (( CAPTURED )); then
  echo "¡Has capturado a $P2!"
  save_battle_results
elif (( HP2 <= 0 )); then
  echo "¡$P1 ha derrotado a $P2!"
  load_inventory
  drop=$(( RANDOM % 10 ))
  if (( drop < 4 )); then
    echo "🏆 ¡El rival dejó caer una Pokébola!"
    add_item "pokeball" 1
  elif (( drop < 7 )); then
    echo "🏆 ¡El rival dejó caer una Poción!"
    add_item "potion" 1
  fi

  # EXP gain
  local exp_gain=$(( LEVEL2 * 15 + 30 ))
  EXP1=$(( EXP1 + exp_gain ))
  echo "📈 ¡$P1 ganó $exp_gain EXP!"
  sleep 0.8

  # Level up check
  LEVEL_UP_MSG=""
  local exp_next=$(( LEVEL1 * 50 ))
  while (( EXP1 >= exp_next )); do
    EXP1=$(( EXP1 - exp_next ))
    LEVEL1=$(( LEVEL1 + 1 ))
    LEVEL_UP_MSG="yes"
    handle_level_up
    exp_next=$(( LEVEL1 * 50 ))
  done

  save_battle_results

  if [[ "$LEVEL_UP_MSG" == "yes" ]]; then
    local exp_next_disp=$(( LEVEL1 * 50 ))
    echo "  EXP: $(exp_bar $EXP1 $exp_next_disp) $EXP1/$exp_next_disp"
    sleep 1
    # Write level up info for hub display
    echo "✨ $P1 ahora es Nv.$LEVEL1!" > "$TMPDIR/levelup_info.txt"
  fi
else
  echo "$P2 ha ganado la batalla!"
  save_battle_results
fi

if (( HP1 <= 0 )); then
  echo
  echo "☠️  Tu Pokémon se ha debilitado..."
  echo "Vuelve al centro de operaciones."
else
  load_inventory
  pokeballs=$(get_item_count "pokeball")
  potions=$(get_item_count "potion")
  echo "❤️  A $P1 le queda $(hp_bar $HP1 $HP1_MAX)"
  echo "📦 Inventario: Pokébola x$pokeballs | Poción x$potions"
fi
echo "Combate finalizado."
