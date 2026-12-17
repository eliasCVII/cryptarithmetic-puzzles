#!/bin/sh
# Busca el puzle mas grande (cantidad de sumandos W, largo L fijo) que cabe en MAX_MB de memoria.
# No busca la solucion: corre una copia de cada version sin la busqueda (solo lee y prepara)
# y mide la memoria maxima del proceso.
# Uso: ./memoria.sh "00 01 04 10" [L=6] [MAX_MB=1024]
cd "$(dirname "$0")/.."
versiones=$1
largo=${2:-6}
max_kb=$(( ${3:-1024} * 1024 ))
dir=results/$(date +%Y-%m-%d_%H%M%S)_$(hostname)_memoria
mkdir -p "$dir/bin"
csv=$dir/memoria.csv
echo "version,W,L,bytes_solicitados,maxrss_kb" > "$csv"

# Paso 1: copia de cada version sin la busqueda
for v in $versiones; do
  sed 's/found = solve_puzzle(p);/found = 0;/' ${v}_main.c > "$dir/bin/${v}_prep.c"
  if cmp -s ${v}_main.c "$dir/bin/${v}_prep.c"; then
    echo "no se pudo quitar la busqueda de $v"
    exit 1
  fi
  cp utilidades.h "$dir/bin/"
  gcc -O2 -o "$dir/bin/$v" "$dir/bin/${v}_prep.c"
done

# Paso 2: medir una version con un W; deja la memoria en la variable kb
medir() {
  python3 experimentos/gen_big.py "$largo" "$2" 1 > "$dir/puzle.txt"
  "./experimentos/maxrss.py" "$dir/bin/$1" "$dir/puzle.txt" 2> "$dir/rss.txt" > "$dir/salida.csv"
  kb=$(awk '/maxrss_kb/ { print $2 }' "$dir/rss.txt")
  bytes=$(awk -F , 'NR == 2 { print $11 }' "$dir/salida.csv")
  echo "$1,$2,$largo,$bytes,$kb" >> "$csv"
  echo "$1 W=$2 bytes=$bytes maxrss=${kb}kB"
}

# Paso 3: por version, duplicar W hasta pasar el limite y luego buscar el borde (precision 1%)
for v in $versiones; do
  w=1000000
  medir $v $w
  while [ "$kb" -le "$max_kb" ]; do
    w=$((w * 2))
    medir $v $w
  done
  hi=$w
  lo=$((w / 2))
  while [ $((hi - lo)) -gt $((hi / 100)) ]; do
    mid=$(((lo + hi) / 2))
    medir $v $mid
    if [ "$kb" -le "$max_kb" ]; then
      lo=$mid
    else
      hi=$mid
    fi
  done
  echo "$v: W maximo en $((max_kb / 1024)) MB = $lo" | tee -a "$dir/resumen.txt"
done
rm -f "$dir/puzle.txt"
echo "listo: $dir"
