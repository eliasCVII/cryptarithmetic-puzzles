#!/bin/sh
# E5: busca el puzle mas grande que se puede preparar con MAX_MB de memoria.
# El puzle sale de agrandar un puzle de Cryptator con escalar.py: se repiten sus sumandos K veces.
# Cada corrida tiene un limite real de memoria (ulimit -v, con con_limite.sh): si el programa
# termina bien (codigo 0) el puzle cabe; si no pudo reservar la memoria, termina con error y no cabe.
# Se corre una copia de cada version sin la busqueda (solo lee y prepara) y se anota tambien la
# memoria que uso de verdad (maxrss).
# Uso: ./memoria.sh "10" [MAX_MB=1024]
cd "$(dirname "$0")/.."
versiones=$1
max_kb=$(( ${2:-1024} * 1024 ))
# puzle base: de los 263 del subconjunto, el que menos nodos necesita al agrandarlo
base="TOMATO+VIOLET=OLDLACE"
asignacion="O=1 T=2 E=3 C=5 A=7 L=0 M=9 I=4 D=6 V=8"
por_copia=2 # sumandos del puzle base
dir=results/$(date +%Y-%m-%d_%H%M%S)_$(hostname)_memoria
mkdir -p "$dir/bin"
echo "base: $base" > "$dir/info.txt"
echo "asignacion: $asignacion" >> "$dir/info.txt"
echo "limite_kb: $max_kb" >> "$dir/info.txt"
echo "maquina: $(hostname) $(uname -sm)" >> "$dir/info.txt"
csv=$dir/memoria.csv
echo "version,K,W,L,bytes_solicitados,maxrss_kb,estado" > "$csv"

# Paso 1: copia de cada version sin la busqueda
for v in $versiones; do
  sed 's/found = solve_puzzle(p);/found = 0;/' ${v}_main.c > "$dir/bin/${v}_prep.c"
  if cmp -s ${v}_main.c "$dir/bin/${v}_prep.c"; then
    echo "no se pudo quitar la busqueda de $v"
    exit 1
  fi
  cp utilidades.h "$dir/bin/"
  gcc -O0 -o "$dir/bin/$v" "$dir/bin/${v}_prep.c"
done

# Paso 2: medir una version con K copias; deja el resultado en la variable estado (0 = cabe)
medir() {
  python3 experimentos/escalar.py "$base" "$asignacion" "$2" > "$dir/puzle.txt"
  ./experimentos/maxrss.py ./experimentos/con_limite.sh "$max_kb" "$dir/bin/$1" "$dir/puzle.txt" \
    > "$dir/salida.csv" 2> "$dir/rss.txt"
  estado=$?
  kb=$(awk '/maxrss_kb/ { print $2 }' "$dir/rss.txt")
  largo=""
  bytes=""
  if [ $estado -eq 0 ]; then
    largo=$(awk -F , 'NR == 2 { print $4 }' "$dir/salida.csv")
    bytes=$(awk -F , 'NR == 2 { print $11 }' "$dir/salida.csv")
  fi
  echo "$1,$2,$(($2 * por_copia)),$largo,$bytes,$kb,$estado" >> "$csv"
  echo "$1 K=$2 W=$(($2 * por_copia)) maxrss=${kb}kB estado=$estado"
}

# Paso 3: por version, duplicar K hasta que no quepa y luego buscar el borde (precision 1%)
for v in $versiones; do
  k=500000
  medir $v $k
  while [ $estado -eq 0 ]; do
    k=$((k * 2))
    medir $v $k
  done
  hi=$k
  lo=$((k / 2))
  while [ $((hi - lo)) -gt $((hi / 100)) ]; do
    mid=$(((lo + hi) / 2))
    medir $v $mid
    if [ $estado -eq 0 ]; then
      lo=$mid
    else
      hi=$mid
    fi
  done
  echo "$v: K = $lo, W maximo en $((max_kb / 1024)) MB = $((lo * por_copia))" | tee -a "$dir/resumen.txt"
done
rm -f "$dir/puzle.txt"
echo "listo: $dir"
