#!/bin/bash
# Selección de dos Pokémon aleatorios y guardado en archivos temporales.
TMPDIR="$HOME/.poke_tmp"
mkdir -p "$TMPDIR"

function get_pokemon() {
  local output
  output=$(krabby random)
  local name=$(echo "$output" | grep -oP "([A-Z][a-z]+)" | head -1)
  echo "$output"
  echo "$name"
}

bash "$HOME/Pokemux/pokemon_banner.sh"

bash "$HOME/Pokemux/pokemon_oak_intro.sh" || exit 0

echo
echo "🎮 Selección de Pokémon para combate 1vs1"
echo
echo "🧑 Tu Pokémon:"
P1_INFO=$(get_pokemon)
P1_NAME=$(echo "$P1_INFO" | tail -1)
echo "$P1_INFO"
echo
echo "🤖 Pokémon Rival:"
P2_INFO=$(get_pokemon)
P2_NAME=$(echo "$P2_INFO" | tail -1)
echo "$P2_INFO"
echo
echo "✅ Pokémon seleccionados:"
echo " 🧑 $P1_NAME vs 🤖 $P2_NAME"
echo

echo "$P1_NAME" > "$TMPDIR/pokemon1.txt"
echo "$P2_NAME" > "$TMPDIR/pokemon2.txt"

# Menú de acción
echo "¿Qué deseas hacer?"
select opcion in "Batallar" "Huir"; do
  case $opcion in
    "Batallar")
      bash "$HOME/Pokemux/pokemon_battle.sh"
      break
      ;;
    "Huir")
      echo "🏃‍♂️ Has huido del combate. ¡Hasta la próxima!"
      exit 0
      ;;
    *)
      echo "Opción inválida. Elegí 1 o 2."
      ;;
  esac
done

