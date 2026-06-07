#!/bin/bash
# pokemon_oak_intro.sh - Intro del Profesor Oak

source "$HOME/Pokemux/pokemon_lib.sh"

TMPDIR="$HOME/.poke_tmp"
mkdir -p "$TMPDIR"

for cmd in curl jq; do
  if ! command -v "$cmd" &>/dev/null; then
    echo "Error: $cmd no está instalado. Instalalo con: pkg install $cmd"
    exit 1
  fi
done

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

# ─── funciones de texto ──────────────────────────────────

escribir() {
  local texto="$1" delay="${2:-0.03}" ch skip=0
  while IFS= read -r -d '' -n 1 ch; do
    printf "%s" "$ch"
    if (( skip == 0 )); then
      sleep "$delay" 2>/dev/null
      if read -t 0 -n 1 -r -s 2>/dev/null; then
        skip=1
      fi
    fi
  done < <(printf "%s" "$texto")
  printf "\n"
}

pausa() {
  sleep "${1:-0.3}"
}

# ─── fetch stats ─────────────────────────────────────────

fetch_stats() {
  local name=$1
  local data
  data=$(curl -s --max-time 10 "https://pokeapi.co/api/v2/pokemon/$(echo "$name" | tr '[:upper:]' '[:lower:]')")
  if [[ -z "$data" ]]; then
    echo "50 50 50 50"
    return
  fi
  local hp=$(echo "$data" | jq '.stats[] | select(.stat.name=="hp") | .base_stat // 50')
  local atk=$(echo "$data" | jq '.stats[] | select(.stat.name=="attack") | .base_stat // 50')
  local def=$(echo "$data" | jq '.stats[] | select(.stat.name=="defense") | .base_stat // 50')
  local spd=$(echo "$data" | jq '.stats[] | select(.stat.name=="speed") | .base_stat // 50')
  echo "$hp $atk $def $spd"
}

fetch_types() {
  local data
  data=$(curl -s --max-time 10 "https://pokeapi.co/api/v2/pokemon/$(echo "$1" | tr '[:upper:]' '[:lower:]')")
  echo "$data" | jq -r '.types[].type.name' 2>/dev/null | paste -sd/
}

# ─── inicio ──────────────────────────────────────────────

clear

while IFS= read -r linea; do
  echo "$linea"
done <<< "$OAK_ART"

echo
printf "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
echo

# ─── diálogo ─────────────────────────────────────────────

DIALOGO_OAK=(
  "¡Hola, joven entrenador!"
  "Me presento: soy el Profesor Oak."
  "Este mundo digital está siendo infectado por unos virus..."
  "...que han tomado la forma de Pokémon salvajes."
  "Estos virus-Pokémon están corrompiendo archivos en tu terminal."
  "Necesito tu ayuda para combatirlos y limpiar el sistema."
  "Tus Pokémon son programas antivirus con forma de criaturas."
  "Lucharás contra los virus, los debilitarás..."
  "...y podrás capturarlos para que se unan a tu equipo."
  "Empieza con un compañero y ve formando tu escuadrón."
  "¿Estás listo para aceptar este desafío?"
)

for linea in "${DIALOGO_OAK[@]}"; do
  escribir "$linea" 0.003
  pausa 0.06
done

echo
printf "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
echo

# ─── elección ────────────────────────────────────────────

opciones_intro=("Aceptar la misión" "Rechazar")
menu_select opciones_intro
case $? in
  0)
    echo
    escribir "¡Excelente! ¡Sabía que podía contar contigo!" 0.003
    pausa 0.1
    escribir "Este será tu primer programa de combate..." 0.003
    pausa 0.1
    ;;
  1)
    echo
    echo "Vaya... qué lástima."
    sleep 1
    echo "Vuelve cuando estés listo, entrenador."
    exit 1
    ;;
esac

# ─── generar starter ─────────────────────────────────────

STARTER_OUTPUT=$(krabby random 2>/dev/null)
STARTER_NAME=$(echo "$STARTER_OUTPUT" | head -1)
STARTER_SPRITE=$(echo "$STARTER_OUTPUT" | tail -n +2)

if [[ -z "$STARTER_NAME" ]]; then
  echo "Error: no se pudo generar un Pokémon. ¿krabby está instalado?"
  exit 1
fi

read -r HP_MAX ATK DEF SPD <<< "$(fetch_stats "$STARTER_NAME")"
TYPES=$(fetch_types "$STARTER_NAME")

[[ -z "$HP_MAX" || "$HP_MAX" -lt 1 ]] && HP_MAX=50
[[ -z "$ATK" || "$ATK" -lt 1 ]] && ATK=50
[[ -z "$DEF" || "$DEF" -lt 1 ]] && DEF=50
[[ -z "$SPD" || "$SPD" -lt 1 ]] && SPD=50
[[ -z "$TYPES" ]] && TYPES="normal"

# ─── mostrar starter ─────────────────────────────────────

echo
printf "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
echo
escribir "¡Este es $STARTER_NAME!" 0.003
pausa 0.08
echo

while IFS= read -r linea; do
  printf '%s\n' "$linea"
done <<< "$STARTER_SPRITE"

echo
printf "  ───  %s  ───\n" "$STARTER_NAME"
echo "  Tipo: $TYPES"
echo "  HP:   $(hp_bar "$HP_MAX" "$HP_MAX")"
echo "  ATK:  $ATK"
echo "  DEF:  $DEF"
echo "  SPD:  $SPD"
echo
escribir "Este será tu compañero digital. Cuídalo bien." 0.003
pausa 0.06
escribir "Los virus-Pokémon están por todo el sistema..." 0.003
pausa 0.06
echo
printf "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n"
sleep 1

# ─── generar movimientos iniciales ───────────────────────

STARTER_DATA=$(curl -s --max-time 10 "https://pokeapi.co/api/v2/pokemon/$(echo "$STARTER_NAME" | tr '[:upper:]' '[:lower:]')")
STARTER_MOVES=($(echo "$STARTER_DATA" | jq -r '.moves[].move.name' 2>/dev/null))
if [[ ${#STARTER_MOVES[@]} -eq 0 ]]; then
  STARTER_MOVES=("tackle" "scratch" "pound" "quick-attack")
fi
STARTER_SEL=($(shuf -e "${STARTER_MOVES[@]}" -n 4 2>/dev/null))
if [[ ${#STARTER_SEL[@]} -lt 4 ]]; then
  STARTER_SEL=("tackle" "growl" "scratch" "pound")
fi
INITIAL_LEVEL=5

# ─── guardar datos ───────────────────────────────────────

echo "$STARTER_NAME|$HP_MAX|$ATK|$DEF|$SPD|$HP_MAX|$TYPES|$INITIAL_LEVEL|0|${STARTER_SEL[0]}|${STARTER_SEL[1]}|${STARTER_SEL[2]}|${STARTER_SEL[3]}" > "$TMPDIR/team.txt"
echo "$STARTER_NAME" > "$TMPDIR/active.txt"

# ─── entregar ítems iniciales ──────────────────────────────

echo "pokeball:6" > "$TMPDIR/inventory.txt"
echo "potion:3" >> "$TMPDIR/inventory.txt"

escribir "Toma estas Pokébolas y Pociones para tu misión." 0.003
pausa 0.06
escribir "¡El sistema te necesita, entrenador!" 0.003
pausa 0.08
