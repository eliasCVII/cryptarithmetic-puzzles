#!/bin/sh
# E7: el puzle mas grande que cabe en 1 GB con la version 10 (el puzle final de la investigacion).
# Los puzles vienen ya generados (pendrive, en puzles/e7/W<W>.txt): el mas grande que cabia en la
# busqueda hecha antes en Linux, algunos un poco mas chicos (por si en este PC cabe algo menos) y
# uno 1% mas grande. Cada corrida tiene un limite real de memoria (ulimit -v, con con_limite.sh)
# y se anota la memoria que uso (medir_memoria.c). No usa Python.
#   Paso 1: 10 (sin la busqueda) con cada puzle: el mas grande que cabe es el puzle maximo.
#   Paso 2: el puzle maximo en 00 a 09 (sin la busqueda): deberia caber en todas.
#   Paso 3: 11 resuelve el puzle maximo de verdad, con el mismo limite, y se verifica la solucion.
#           (10 tardaria dias: su tiempo se estima en E8 con la recta de E6.)
# Uso: sh experimentos/e7_puzle_maximo.sh [MAX_MB=1024]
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
gcc -O0 -o "$dir/bin/medir_memoria" experimentos/medir_memoria.c

# medir VERSION W: corre la copia sin busqueda con el puzle W y el limite; agrega una fila a memoria.csv
echo "version,W,bytes_solicitados,maxrss_kb,cabe" > "$dir/memoria.csv"
medir() {
  "$dir/bin/medir_memoria" sh experimentos/con_limite.sh "$max_kb" "$dir/bin/$1" "puzles/e7/W$2.txt" \
    > "$dir/salida.csv" 2> "$dir/rss.txt"
  estado=$?
  kb=$(awk '/maxrss_kb/ { print $2 }' "$dir/rss.txt")
  bytes=$(awk -F , 'NR == 2 { print $11 }' "$dir/salida.csv")
  if [ $estado -eq 0 ]; then cabe=si; else cabe=no; fi
  echo "$1,$2,$bytes,$kb,$cabe" >> "$dir/memoria.csv"
  echo "$1 W=$2 maxrss=${kb}kB cabe=$cabe"
}

# Paso 1: el borde con 10; el puzle maximo es el W mas grande que cabe
maximo=""
for w in $(ls puzles/e7 | sed 's/^W//; s/\.txt$//' | sort -n); do
  medir 10 $w
  if [ $cabe = si ]; then
    maximo=$w
  fi
done
echo "puzle maximo: W=$maximo"

# Paso 2: el puzle maximo en 00 a 09
for v in 00 01 02 03 04 05 06 07 08 09; do
  medir $v $maximo
done

# Paso 3: resolverlo de verdad con 11
"$dir/bin/medir_memoria" sh experimentos/con_limite.sh "$max_kb" "$dir/bin/11_completa" "puzles/e7/W$maximo.txt" \
  > "$dir/final_11.csv" 2> "$dir/rss.txt"
estado=$?
kb=$(awk '/maxrss_kb/ { print $2 }' "$dir/rss.txt")
solucion=no_termino
if [ $estado -eq 0 ]; then
  solucion=$(sh experimentos/verificar.sh "puzles/e7/W$maximo.txt" "$dir/final_11.csv")
fi
echo "version,W,L,letras,encontrada,lectura_s,preparacion_s,busqueda_s,nodos,bytes_solicitados,maxrss_kb,estado,solucion" > "$dir/final.csv"
awk -F , -v kb="$kb" -v e="$estado" -v s="$solucion" \
  'NR == 2 { print "11," $3 "," $4 "," $5 "," $6 "," $7 "," $8 "," $9 "," $10 "," $11 "," kb "," e "," s }
   END { if (NR < 2) print "11,,,,,,,,,," kb "," e "," s }' "$dir/final_11.csv" >> "$dir/final.csv"
tail -n 1 "$dir/final.csv"
echo "listo: $dir"
