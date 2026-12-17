#!/bin/sh
# Parte 5 (E5): el puzle mas grande (W) que cabe en 1 GB con la version 10, que acumula todas
# las mejoras de busqueda. Ese es el puzle final de la investigacion.
# 10 es la que mas bytes usa por sumando (texto + matriz), asi que su puzle mas grande
# deberia caber tambien en 00 a 09: el paso 2 lo comprueba midiendo cada una con ese puzle.
cd "$(dirname "$0")/.."

# Paso 1: W maximo de 10
./experimentos/memoria.sh "10" 6 1024
dir=$(ls -d results/*_memoria | tail -n 1)

# Paso 2: el puzle mas grande de 10, medido en 00 a 09 (sin la busqueda, igual que memoria.sh)
wmax=$(awk '$1 == "10:" { print $NF }' "$dir/resumen.txt")
python3 experimentos/gen_big.py 6 "$wmax" 1 > "$dir/puzle.txt"
echo "version,W,bytes_solicitados,maxrss_kb,cabe_en_1GB" > "$dir/cabe_en_todas.csv"
for v in 00 01 02 03 04 05 06 07 08 09; do
  sed 's/found = solve_puzzle(p);/found = 0;/' ${v}_main.c > "$dir/bin/${v}_prep.c"
  gcc -O2 -o "$dir/bin/$v" "$dir/bin/${v}_prep.c"
  ./experimentos/maxrss.py "$dir/bin/$v" "$dir/puzle.txt" > "$dir/salida.csv" 2> "$dir/rss.txt"
  kb=$(awk '/maxrss_kb/ { print $2 }' "$dir/rss.txt")
  bytes=$(awk -F , 'NR == 2 { print $11 }' "$dir/salida.csv")
  cabe=$(awk -v kb="$kb" 'BEGIN { print (kb <= 1024 * 1024) ? "si" : "no" }')
  echo "$v,$wmax,$bytes,$kb,$cabe" >> "$dir/cabe_en_todas.csv"
  echo "$v W=$wmax maxrss=${kb}kB cabe=$cabe"
done
rm -f "$dir/puzle.txt"
echo "listo: $dir"
