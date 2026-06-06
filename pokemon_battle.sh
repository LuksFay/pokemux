#!/bin/bash
TMPDIR="$HOME/.poke_tmp"

for cmd in curl jq; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "Error: $cmd no está instalado. Instalalo con: pkg install $cmd"
    exit 1
  fi
done

if [[ ! -f "$TMPDIR/pokemon1.txt" || ! -f "$TMPDIR/pokemon2.txt" ]]; then
  echo "Ejecutá pokemon_select.sh primero."
  exit 1
fi

P1=$(cat "$TMPDIR/pokemon1.txt")
P2=$(cat "$TMPDIR/pokemon2.txt")

fetch_pokemon() {
  curl -s --max-time 10 "https://pokeapi.co/api/v2/pokemon/$(echo "$1" | tr '[:upper:]' '[:lower:]')"
}
fetch_move() {
  curl -s --max-time 5 "https://pokeapi.co/api/v2/move/$(echo "$1" | tr '[:upper:]' '[:lower:]')"
}

get_stats() {
  local data=$1 name=$2
  if [[ -z "$data" ]]; then
    echo "Advertencia: no se pudieron obtener datos de $name. Usando stats por defecto." >&2
    echo "50 50 50 50"
    return
  fi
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

get_moves() {
  local data=$1 pname=$2
  local all=($(echo "$data" | jq -r '.moves[].move.name' 2>/dev/null))
  if [[ ${#all[@]} -eq 0 ]]; then
    echo "Advertencia: $pname no tiene movimientos en la API. Usando genéricos." >&2
    all=("tackle" "scratch" "pound" "quick-attack")
  fi
  local sel=($(shuf -e "${all[@]}" -n 4))
  local move power acc mtype mdata
  for move in "${sel[@]}"; do
    mdata=$(fetch_move "$move")
    [[ -z "$mdata" ]] && mdata='{"power":40,"accuracy":100,"type":{"name":"normal"}}'
    power=$(echo "$mdata" | jq '.power // 0')
    acc=$(echo "$mdata" | jq '.accuracy // 0')
    mtype=$(echo "$mdata" | jq -r '.type.name // "normal"')
    [[ "$acc" == "null" || -z "$acc" ]] && acc=100
    [[ "$power" == "null" || -z "$power" || "$power" -eq 0 ]] && power=40
    echo "$move|$power|$acc|$mtype"
  done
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

echo "Preparando combate: $P1 vs $P2"
echo "Cargando datos desde la PokeAPI..."

DATA1=$(fetch_pokemon "$P1")
DATA2=$(fetch_pokemon "$P2")

read HP1 ATK1 DEF1 SPD1 <<< "$(get_stats "$DATA1" "$P1")"
read HP2 ATK2 DEF2 SPD2 <<< "$(get_stats "$DATA2" "$P2")"

TYPE1=$(get_types "$DATA1")
TYPE2=$(get_types "$DATA2")

LEVEL1=$(( RANDOM % 31 + 20 ))
LEVEL2=$(( RANDOM % 31 + 20 ))

mapfile -t MOVES1 < <(get_moves "$DATA1" "$P1")
mapfile -t MOVES2 < <(get_moves "$DATA2" "$P2")

HP1_MAX=$HP1
HP2_MAX=$HP2

echo
echo "================== COMBATE =================="
echo "$P1 (Nv.$LEVEL1) [$TYPE1] vs $P2 (Nv.$LEVEL2) [$TYPE2]"
echo "============================================="

if (( SPD1 >= SPD2 )); then
  FIRST="$P1"; SECOND="$P2"
  F_HP=$HP1; S_HP=$HP2
  F_HP_MAX=$HP1_MAX; S_HP_MAX=$HP2_MAX
  F_ATK=$ATK1; F_DEF=$DEF1
  S_ATK=$ATK2; S_DEF=$DEF2
  F_LV=$LEVEL1; S_LV=$LEVEL2
  F_TYPES=$TYPE1; S_TYPES=$TYPE2
  F_MOVES=("${MOVES1[@]}"); S_MOVES=("${MOVES2[@]}")
  F_ICON="Tu"; S_ICON="Rival"
else
  FIRST="$P2"; SECOND="$P1"
  F_HP=$HP2; S_HP=$HP1
  F_HP_MAX=$HP2_MAX; S_HP_MAX=$HP1_MAX
  F_ATK=$ATK2; F_DEF=$DEF2
  S_ATK=$ATK1; S_DEF=$DEF1
  F_LV=$LEVEL2; S_LV=$LEVEL1
  F_TYPES=$TYPE2; S_TYPES=$TYPE1
  F_MOVES=("${MOVES2[@]}"); S_MOVES=("${MOVES1[@]}")
  F_ICON="Rival"; S_ICON="Tu"
fi

turn=1
while (( F_HP > 0 && S_HP > 0 )); do
  echo
  echo "--------------- Turno $turn ---------------"

  for side in 0 1; do
    (( side == 0 && F_HP <= 0 )) && continue
    (( side == 1 && S_HP <= 0 )) && continue

    if (( side == 0 )); then
      name=$FIRST; lv=$F_LV; atk=$F_ATK; def=$S_DEF; types=$F_TYPES
      moves=("${F_MOVES[@]}"); icon=$F_ICON
    else
      name=$SECOND; lv=$S_LV; atk=$S_ATK; def=$F_DEF; types=$S_TYPES
      moves=("${S_MOVES[@]}"); icon=$S_ICON
    fi

    if [[ ${#moves[@]} -eq 0 ]]; then
      echo "  $name no tiene movimientos válidos. Usa Placaje!"
      move="placaje"; power=40; acc=100; mtype="normal"
    else
      idx=$(( RANDOM % ${#moves[@]} ))
      IFS='|' read -r move power acc mtype <<< "${moves[$idx]}"
    fi

    echo "$icon $name (Nv.$lv) usa [$move] ($mtype)!"

    if (( RANDOM % 100 >= acc )); then
      echo "  ¡Pero falló!"
      sleep 0.8
      continue
    fi

    dmg=$(calc_damage "$lv" "$power" "$atk" "$def")
    mult=100
    if has_type "$types" "$mtype"; then
      mult=$(( mult * 150 / 100 ))
    fi
    if (( RANDOM % 16 == 0 )); then
      mult=$(( mult * 150 / 100 ))
      echo "  ¡Golpe crítico!"
    fi
    dmg=$(( dmg * mult / 100 ))
    (( dmg < 1 )) && dmg=1

    if (( side == 0 )); then
      S_HP=$(( S_HP - dmg ))
      (( S_HP < 0 )) && S_HP=0
    else
      F_HP=$(( F_HP - dmg ))
      (( F_HP < 0 )) && F_HP=0
    fi

    echo "  Causó $dmg de daño!"
    echo "  $FIRST:  $(hp_bar $F_HP $F_HP_MAX)"
    echo "  $SECOND: $(hp_bar $S_HP $S_HP_MAX)"

    (( F_HP <= 0 || S_HP <= 0 )) && break
    sleep 0.8
  done

  (( F_HP <= 0 || S_HP <= 0 )) && break
  ((turn++))
  sleep 1
done

echo
echo "============================================="
if (( F_HP <= 0 )); then
  echo "$SECOND ha ganado la batalla!"
else
  echo "$FIRST ha ganado la batalla!"
fi
echo "Combate finalizado."
