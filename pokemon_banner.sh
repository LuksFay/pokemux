#!/bin/bash
# pokemon_banner.sh - Muestra el banner de Pokémon con animación:
# aparece centrado en la pantalla y luego sube hasta arriba.

TMPDIR="$HOME/.poke_tmp"
mkdir -p "$TMPDIR"

BANNER_FILE="$TMPDIR/pokemon_banner.txt"

cat > "$BANNER_FILE" << 'ENDOFBANNER'
                           .::.
                              .;:**'
                              `                  0
  .:XHHHHk.              db.   .;;.     dH  MX   0
oMMMMMMMMMMM       ~MM  dMMP :MMMMMR   MMM  MR      ~MRMN
QMMMMMb  "MMX       MMMMMMP !MX' :M~   MMM MMM  .oo. XMMM 'MMM
  `MMMM.  )M> :X!Hk. MMMM   XMM.o"  .  MMMMMMM X?XMMM MMM>!MMP
   'MMMb.dM! XM M'?M MMMMMX.`MMMMMMMM~ MM MMM XM `" MX MMXXMM
    ~MMMMM~ XMM. .XM XM`"MMMb.~*?**~ .MMX M t MMbooMM XMMMMMP
     ?MMM>  YMMMMMM! MM   `?MMRb.    `"""   !L"MMMMM XM IMMM
      MMMX   "MMMM"  MM       ~%:           !Mh.""" dMI IMMP
      'MMM.                                             IMX
       ~M!M                                             IMP
ENDOFBANNER

LINES=$(tput lines 2>/dev/null || echo 24)
COLS=$(tput cols 2>/dev/null || echo 80)

mapfile -t banner_lines < "$BANNER_FILE"
BANNER_LINES=${#banner_lines[@]}
START_ROW=$(( (LINES - BANNER_LINES) / 2 ))
(( START_ROW < 1 )) && START_ROW=1

clear

for ((i = 0; i < BANNER_LINES; i++)); do
  tput cup $((START_ROW + i)) 0
  echo -n "${banner_lines[$i]}"
done

sleep 0.3

for ((row = START_ROW - 1; row >= 1; row--)); do
  for ((i = 0; i < BANNER_LINES; i++)); do
    tput cup $((row + i + 1)) 0
    tput el
    tput cup $((row + i)) 0
    echo -n "${banner_lines[$i]}"
  done
  sleep 0.005
done

for ((i = 0; i < BANNER_LINES; i++)); do
  tput cup $((1 + i)) 0
  echo -n "${banner_lines[$i]}"
done

tput cup $((BANNER_LINES + 1)) 0
