#!/bin/sh
# Parte 3 (E7): orden de los sumandos. Todas las permutaciones de los sumandos de los puzles
# del subconjunto con 2 a 5 sumandos, resueltas con la version 10. Indicador: nodos
# (no tienen ruido, asi que basta una corrida).
# Uso: ./parte3_e7.sh ["2 3 4 5"]
cd "$(dirname "$0")/.."
ws=${1:-2 3 4 5}
dir=results/$(date +%Y-%m-%d_%H%M%S)_$(hostname)_e7
mkdir -p "$dir"
echo "fecha: $(date '+%d/%m/%Y %H:%M:%S')" > "$dir/info.txt"
echo "maquina: $(hostname) $(uname -sm)" >> "$dir/info.txt"
echo "compilador: $(gcc --version | head -n 1) -O0" >> "$dir/info.txt"
echo "sumandos: $ws  version: 10" >> "$dir/info.txt"

# Paso 1: generar las permutaciones y el mapa (linea -> puzle, permutacion, si es el orden original)
python3 experimentos/permutaciones.py subconjunto.txt "$ws" > "$dir/permutaciones.txt" 2> "$dir/mapa.csv"
echo "permutaciones: $(wc -l < "$dir/permutaciones.txt")"

# Paso 2: resolverlas
gcc -O0 -o "$dir/10" 10_main.c
"$dir/10" "$dir/permutaciones.txt" > "$dir/salida.csv"
echo "listo: $dir"
