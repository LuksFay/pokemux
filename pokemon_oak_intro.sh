#!/bin/bash
# pokemon_oak_intro.sh - Intro del Profesor Oak después del banner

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

DIALOGO_OAK=(
  "¡Hola, joven entrenador!"
  "Te estaba esperando..."
  "Tengo una misión muy importante para ti."
  "¿Estás listo para embarcarte en esta aventura?"
)

limpiar_linea() {
  tput el 2>/dev/null || printf '\033[K'
}

mostrar_con_efecto() {
  local texto="$1"
  local delay="${2:-0.03}"
  for ((i=0; i<${#texto}; i++)); do
    echo -n "${texto:$i:1}"
    sleep "$delay"
  done
  echo
}

clear

# Mostrar arte de Oak
while IFS= read -r linea; do
  echo "$linea"
done <<< "$OAK_ART"

echo
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo

# Diálogo línea por línea
for linea in "${DIALOGO_OAK[@]}"; do
  mostrar_con_efecto "$linea" 0.03
  sleep 0.4
done

echo
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo

PS3="Elegí una opción: "
select opcion in "Aceptar la misión" "Rechazar"; do
  case $opcion in
    "Aceptar la misión")
      echo
      echo "¡Excelente! ¡Sabía que podía contar contigo!"
      sleep 1
      echo "¡Aquí tienes un Pokémon para comenzar!"
      sleep 1
      break
      ;;
    "Rechazar")
      echo
      echo "Vaya... qué lástima."
      sleep 1
      echo "Vuelve cuando estés listo, entrenador."
      exit 1
      ;;
    *)
      echo "Opción inválida. Elegí 1 o 2."
      ;;
  esac
done
