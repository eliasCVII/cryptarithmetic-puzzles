#!/bin/sh
# E4: orden de los sumandos. Todas las permutaciones de los sumandos de los puzles del subconjunto
# con 2 a 5 sumandos (ya generadas en puzles/), resueltas con la version 10.
# Indicador: nodos (no tienen ruido, asi que basta una corrida).
cd "$(dirname "$0")/.."
dir=results/$(date +%Y-%m-%d_%H%M%S)_$(hostname)_e4
mkdir -p "$dir"
echo "fecha: $(date '+%d/%m/%Y %H:%M:%S')" > "$dir/info.txt"
echo "maquina: $(hostname) $(uname -sm)" >> "$dir/info.txt"
echo "compilador: $(gcc --version | head -n 1) -O0" >> "$dir/info.txt"
cp puzles/e4_mapa.csv "$dir/mapa.csv"
gcc -O0 -o "$dir/10" 10_main.c
"$dir/10" puzles/e4_permutaciones.txt > "$dir/salida.csv"
echo "listo: $dir"
