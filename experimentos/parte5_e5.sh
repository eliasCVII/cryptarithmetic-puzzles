#!/bin/sh
# Parte 5 (E5): el puzle mas grande que cabe en 1 GB con la version 10, que acumula todas las
# mejoras de busqueda. Ese es el puzle final de la investigacion.
#   Paso 1: buscar su tamano (memoria.sh, con un limite real de memoria).
#   Paso 2: comprobar que ese puzle cabe tambien en 00 a 09 (usan menos bytes por sumando).
#   Paso 3: resolverlo de verdad con 10 y con 11, con el mismo limite, y verificar la solucion.
# Uso: ./parte5_e5.sh [MAX_MB=1024]
cd "$(dirname "$0")/.."
max_mb=${1:-1024}
max_kb=$((max_mb * 1024))

# Paso 1: tamano maximo con 10
./experimentos/memoria.sh "10" "$max_mb"
dir=$(ls -d results/*_memoria | tail -n 1)
k=$(awk '$1 == "10:" { print $4 }' "$dir/resumen.txt" | tr -d ,)
base=$(sed -n 's/^base: //p' "$dir/info.txt")
asignacion=$(sed -n 's/^asignacion: //p' "$dir/info.txt")
python3 experimentos/escalar.py "$base" "$asignacion" "$k" > "$dir/puzle.txt"

# Paso 2: el mismo puzle en 00 a 09, sin la busqueda
echo "version,W,bytes_solicitados,maxrss_kb,cabe" > "$dir/cabe_en_todas.csv"
for v in 00 01 02 03 04 05 06 07 08 09; do
  sed 's/found = solve_puzzle(p);/found = 0;/' ${v}_main.c > "$dir/bin/${v}_prep.c"
  gcc -O0 -o "$dir/bin/$v" "$dir/bin/${v}_prep.c"
  ./experimentos/maxrss.py ./experimentos/con_limite.sh "$max_kb" "$dir/bin/$v" "$dir/puzle.txt" \
    > "$dir/salida.csv" 2> "$dir/rss.txt"
  estado=$?
  kb=$(awk '/maxrss_kb/ { print $2 }' "$dir/rss.txt")
  w=$(awk -F , 'NR == 2 { print $3 }' "$dir/salida.csv")
  bytes=$(awk -F , 'NR == 2 { print $11 }' "$dir/salida.csv")
  if [ $estado -eq 0 ]; then cabe=si; else cabe=no; fi
  echo "$v,$w,$bytes,$kb,$cabe" >> "$dir/cabe_en_todas.csv"
  echo "$v maxrss=${kb}kB cabe=$cabe"
done

# Paso 3: resolverlo de verdad (versiones completas, -O0, con el limite de memoria)
echo "version,W,L,letras,encontrada,lectura_s,preparacion_s,busqueda_s,nodos,bytes_solicitados,maxrss_kb,estado,solucion" > "$dir/final.csv"
for v in 10 11; do
  gcc -O0 -o "$dir/bin/${v}_completa" ${v}_main.c
  ./experimentos/maxrss.py ./experimentos/con_limite.sh "$max_kb" "$dir/bin/${v}_completa" "$dir/puzle.txt" \
    > "$dir/final_$v.csv" 2> "$dir/rss.txt"
  estado=$?
  kb=$(awk '/maxrss_kb/ { print $2 }' "$dir/rss.txt")
  solucion=no_termino
  if [ $estado -eq 0 ]; then
    solucion=$(python3 experimentos/verificar.py "$dir/puzle.txt" "$dir/final_$v.csv")
  fi
  awk -F , -v kb="$kb" -v e="$estado" -v s="$solucion" -v v="$v" \
    'NR == 2 { print v "," $3 "," $4 "," $5 "," $6 "," $7 "," $8 "," $9 "," $10 "," $11 "," kb "," e "," s }
     END { if (NR < 2) print v ",,,,,,,,,," kb "," e "," s }' "$dir/final_$v.csv" >> "$dir/final.csv"
  tail -n 1 "$dir/final.csv"
done
rm -f "$dir/puzle.txt"
echo "listo: $dir"
