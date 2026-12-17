#!/bin/sh
# E7: el puzle mas grande que cabe en 1 GB con la version 10 (el puzle final de la investigacion).
# Los dos puzles vienen ya generados (pendrive, en puzles/e7/): max.txt, el mas grande que cabe
# segun la busqueda hecha antes en Linux, y mayor.txt, 1% mas grande. Cada corrida tiene un limite
# real de memoria (ulimit -v, con con_limite.sh) y se anota la memoria que uso (maxrss.py).
#   Paso 1: 10 (sin la busqueda) con max.txt debe caber, y con mayor.txt no.
#   Paso 2: max.txt en 00 a 09 (sin la busqueda): deberia caber en todas.
#   Paso 3: 11 resuelve max.txt de verdad, con el mismo limite, y se verifica la solucion.
#           (10 tardaria dias: su tiempo se estima en E8 con la recta de E6.)
# Uso: ./e7_puzle_maximo.sh [MAX_MB=1024]
cd "$(dirname "$0")/.."
max_kb=$(( ${1:-1024} * 1024 ))
dir=results/$(date +%Y-%m-%d_%H%M%S)_$(hostname)_e7
mkdir -p "$dir/bin"
cp utilidades.h "$dir/bin/"
echo "fecha: $(date '+%d/%m/%Y %H:%M:%S')" > "$dir/info.txt"
echo "maquina: $(hostname) $(uname -sm)" >> "$dir/info.txt"
echo "compilador: $(gcc --version | head -n 1) -O0" >> "$dir/info.txt"
echo "limite_kb: $max_kb" >> "$dir/info.txt"

# Paso 0: copias de 00 a 10 sin la busqueda (solo leen y preparan) y 11 completa
for v in 00 01 02 03 04 05 06 07 08 09 10; do
  sed 's/found = solve_puzzle(p);/found = 0;/' ${v}_main.c > "$dir/bin/${v}_prep.c"
  gcc -O0 -o "$dir/bin/$v" "$dir/bin/${v}_prep.c"
done
gcc -O0 -o "$dir/bin/11_completa" 11_main.c

# medir VERSION PUZLE: corre la copia sin busqueda con el limite y agrega una fila a memoria.csv
echo "version,puzle,W,bytes_solicitados,maxrss_kb,cabe" > "$dir/memoria.csv"
medir() {
  ./experimentos/maxrss.py ./experimentos/con_limite.sh "$max_kb" "$dir/bin/$1" "puzles/e7/$2.txt" \
    > "$dir/salida.csv" 2> "$dir/rss.txt"
  estado=$?
  kb=$(awk '/maxrss_kb/ { print $2 }' "$dir/rss.txt")
  w=$(($(tr -cd + < "puzles/e7/$2.txt" | wc -c) + 1))
  bytes=$(awk -F , 'NR == 2 { print $11 }' "$dir/salida.csv")
  if [ $estado -eq 0 ]; then cabe=si; else cabe=no; fi
  echo "$1,$2,$w,$bytes,$kb,$cabe" >> "$dir/memoria.csv"
  echo "$1 $2 W=$w maxrss=${kb}kB cabe=$cabe"
}

# Paso 1: el borde con 10
medir 10 max
medir 10 mayor

# Paso 2: el puzle maximo en 00 a 09
for v in 00 01 02 03 04 05 06 07 08 09; do
  medir $v max
done

# Paso 3: resolverlo de verdad con 11
./experimentos/maxrss.py ./experimentos/con_limite.sh "$max_kb" "$dir/bin/11_completa" puzles/e7/max.txt \
  > "$dir/final_11.csv" 2> "$dir/rss.txt"
estado=$?
kb=$(awk '/maxrss_kb/ { print $2 }' "$dir/rss.txt")
solucion=no_termino
if [ $estado -eq 0 ]; then
  solucion=$(python3 experimentos/verificar.py puzles/e7/max.txt "$dir/final_11.csv")
fi
echo "version,W,L,letras,encontrada,lectura_s,preparacion_s,busqueda_s,nodos,bytes_solicitados,maxrss_kb,estado,solucion" > "$dir/final.csv"
awk -F , -v kb="$kb" -v e="$estado" -v s="$solucion" \
  'NR == 2 { print "11," $3 "," $4 "," $5 "," $6 "," $7 "," $8 "," $9 "," $10 "," $11 "," kb "," e "," s }
   END { if (NR < 2) print "11,,,,,,,,,," kb "," e "," s }' "$dir/final_11.csv" >> "$dir/final.csv"
tail -n 1 "$dir/final.csv"
echo "listo: $dir"
