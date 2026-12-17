#!/bin/sh
# E7: el puzle mas grande que cabe en 1 GB con la version 10, que acumula todas las mejoras
# de busqueda. Ese es el puzle final de la investigacion (aleatorio, gen_big.py, L = 6).
#   Paso 1: buscar su tamano con un limite real de memoria (memoria.sh).
#   Paso 2: comprobar que ese puzle cabe tambien en 00 a 09 (usan menos bytes por sumando).
#   Paso 3: resolverlo de verdad con 11, con el mismo limite, y verificar la solucion.
#           (10 tardaria dias: su tiempo se estima en E8 con la recta de E6.)
# Uso: ./e7_puzle_maximo.sh [MAX_MB=1024]
cd "$(dirname "$0")/.."
max_mb=${1:-1024}
max_kb=$((max_mb * 1024))

# Paso 1: tamano maximo con 10
./experimentos/memoria.sh "10" 6 "$max_mb"
dir=$(ls -d results/*_e7 | tail -n 1)
w=$(awk '$1 == "10:" { print $NF }' "$dir/resumen.txt")
python3 experimentos/gen_big.py 6 "$w" 1 > "$dir/puzle.txt"

# Paso 2: el mismo puzle en 00 a 09, sin la busqueda
echo "version,W,bytes_solicitados,maxrss_kb,cabe" > "$dir/cabe_en_todas.csv"
for v in 00 01 02 03 04 05 06 07 08 09; do
  sed 's/found = solve_puzzle(p);/found = 0;/' ${v}_main.c > "$dir/bin/${v}_prep.c"
  gcc -O0 -o "$dir/bin/$v" "$dir/bin/${v}_prep.c"
  ./experimentos/maxrss.py ./experimentos/con_limite.sh "$max_kb" "$dir/bin/$v" "$dir/puzle.txt" \
    > "$dir/salida.csv" 2> "$dir/rss.txt"
  estado=$?
  kb=$(awk '/maxrss_kb/ { print $2 }' "$dir/rss.txt")
  bytes=$(awk -F , 'NR == 2 { print $11 }' "$dir/salida.csv")
  if [ $estado -eq 0 ]; then cabe=si; else cabe=no; fi
  echo "$v,$w,$bytes,$kb,$cabe" >> "$dir/cabe_en_todas.csv"
  echo "$v maxrss=${kb}kB cabe=$cabe"
done

# Paso 3: resolverlo de verdad con 11 (version completa, -O0, con el limite de memoria)
gcc -O0 -o "$dir/bin/11_completa" 11_main.c
./experimentos/maxrss.py ./experimentos/con_limite.sh "$max_kb" "$dir/bin/11_completa" "$dir/puzle.txt" \
  > "$dir/final_11.csv" 2> "$dir/rss.txt"
estado=$?
kb=$(awk '/maxrss_kb/ { print $2 }' "$dir/rss.txt")
solucion=no_termino
if [ $estado -eq 0 ]; then
  solucion=$(python3 experimentos/verificar.py "$dir/puzle.txt" "$dir/final_11.csv")
fi
echo "version,W,L,letras,encontrada,lectura_s,preparacion_s,busqueda_s,nodos,bytes_solicitados,maxrss_kb,estado,solucion" > "$dir/final.csv"
awk -F , -v kb="$kb" -v e="$estado" -v s="$solucion" \
  'NR == 2 { print "11," $3 "," $4 "," $5 "," $6 "," $7 "," $8 "," $9 "," $10 "," $11 "," kb "," e "," s }
   END { if (NR < 2) print "11,,,,,,,,,," kb "," e "," s }' "$dir/final_11.csv" >> "$dir/final.csv"
tail -n 1 "$dir/final.csv"
rm -f "$dir/puzle.txt"
echo "listo: $dir"
