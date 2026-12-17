#!/bin/sh
# Busca el puzle mas grande (cantidad de sumandos W) que se puede preparar con
# MAX_MB de memoria. Los puzles son aleatorios (gen_big.py, palabras de L letras, semilla 1).
# Cada corrida tiene un limite real de memoria (ulimit -v, con con_limite.sh): si el programa
# termina bien (codigo 0) el puzle cabe; si no pudo reservar la memoria, termina con error y no cabe.
# Se corre una copia de cada version sin la busqueda (solo lee y prepara) y se anota tambien la
# memoria que uso de verdad (medir_memoria.c).
# Se corre aqui en Linux (no en la U), para saber que W_MAX generar para E7 (generar_puzles.sh).
# Uso: ./generar/buscar_borde.sh "10" [L=6] [MAX_MB=1024]
cd "$(dirname "$0")/.."
versiones=$1
largo=${2:-6}
max_kb=$(( ${3:-1024} * 1024 ))
dir=results/$(date +%Y-%m-%d_%H%M%S)_$(hostname)_borde
mkdir -p "$dir/bin"
echo "largo: $largo" > "$dir/info.txt"
echo "limite_kb: $max_kb" >> "$dir/info.txt"
echo "maquina: $(hostname) $(uname -sm)" >> "$dir/info.txt"
csv=$dir/memoria.csv
echo "version,W,L,bytes_solicitados,maxrss_kb,estado" > "$csv"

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
gcc -O0 -o "$dir/bin/medir_memoria" experimentos/medir_memoria.c

# Paso 2: medir una version con W sumandos; deja el resultado en la variable estado (0 = cabe)
medir() {
  python3 generar/gen_big.py "$largo" "$2" 1 > "$dir/puzle.txt"
  "$dir/bin/medir_memoria" sh experimentos/con_limite.sh "$max_kb" "$dir/bin/$1" "$dir/puzle.txt" \
    > "$dir/salida.csv" 2> "$dir/rss.txt"
  estado=$?
  kb=$(awk '/maxrss_kb/ { print $2 }' "$dir/rss.txt")
  bytes=""
  if [ $estado -eq 0 ]; then
    bytes=$(awk -F , 'NR == 2 { print $11 }' "$dir/salida.csv")
  fi
  echo "$1,$2,$largo,$bytes,$kb,$estado" >> "$csv"
  echo "$1 W=$2 maxrss=${kb}kB estado=$estado"
}

# Paso 3: por version, duplicar W hasta que no quepa y luego buscar el borde (precision 1%)
for v in $versiones; do
  w=1000000
  medir $v $w
  while [ $estado -eq 0 ]; do
    w=$((w * 2))
    medir $v $w
  done
  hi=$w
  lo=$((w / 2))
  while [ $((hi - lo)) -gt $((hi / 100)) ]; do
    mid=$(((lo + hi) / 2))
    medir $v $mid
    if [ $estado -eq 0 ]; then
      lo=$mid
    else
      hi=$mid
    fi
  done
  echo "$v: W maximo en $((max_kb / 1024)) MB = $lo" | tee -a "$dir/resumen.txt"
done
rm -f "$dir/puzle.txt"
echo "listo: $dir"
