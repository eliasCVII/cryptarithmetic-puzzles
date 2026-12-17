#!/bin/sh
# Parte 6: comprobar la estimacion de E6 lejos de donde se midio.
#   Paso 1: resolver completo un puzle con W muy grande (1 millon de sumandos por defecto) con la
#           version 10 y comparar con la recta a*W + b de E4 (analizar.sh, argumento DIR_LEJANO).
#   Paso 2: resolver de verdad, con la version 11, el puzle final: el mas grande que cabe en 1 GB
#           con la version 10 segun E5 (la parte 5 debe haber corrido antes en esta maquina).
# Uso: ./parte6_control_lejano.sh [W=1048576]
cd "$(dirname "$0")/.."

# Paso 1: control lejano con la version 10 (repite su duplicacion, que tarda segundos)
./experimentos/duplicacion.sh "10" 6 16 262144 "${1:-1048576}"

# Paso 2: el puzle final (el mas grande de 10) resuelto con la version 11
resumen=$(ls -d results/*_memoria | tail -n 1)/resumen.txt
wmax=$(awk '$1 == "10:" { print $NF }' "$resumen")
if [ -z "$wmax" ]; then
  echo "no hay W maximo de 10 en $resumen: correr antes la parte 5"
  exit 1
fi
dir=results/$(date +%Y-%m-%d_%H%M%S)_$(hostname)_puzle_1gb
mkdir -p "$dir"
echo "W maximo de 10 tomado de: $resumen" > "$dir/info.txt"
echo "compilador: $(gcc --version | head -n 1) -O0" >> "$dir/info.txt"
gcc -O0 -o "$dir/11" 11_main.c
python3 experimentos/gen_big.py 6 "$wmax" 1 > "$dir/puzle.txt"
./experimentos/maxrss.py "$dir/11" "$dir/puzle.txt" > "$dir/salida.csv" 2> "$dir/rss.txt"
rm -f "$dir/puzle.txt"
awk -F , 'NR == 2 { print "11 W=" $3 " encontrada=" $6 " lectura=" $7 "s preparacion=" $8 "s busqueda=" $9 "s nodos=" $10 }' "$dir/salida.csv"
cat "$dir/rss.txt"
echo "listo: $dir"
