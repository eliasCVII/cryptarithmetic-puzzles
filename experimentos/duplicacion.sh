#!/bin/sh
# E4: costo por nodo al duplicar la cantidad de sumandos W (largo L fijo, puzles sinteticos).
# Indicador: tiempo de busqueda / nodos (cada W es otro puzle, con otra cantidad de nodos).
# Regla de detencion: se duplica W hasta que las ultimas 3 razones costo(2W)/costo(W)
# difieren entre si en menos de 0.3 (el crecimiento se estabilizo), o hasta W_MAX.
# Puntos de control (opcional): despues de estabilizarse, se mide tambien cada W de CONTROL,
# para comprobar que la recta ajustada se mantiene lejos de donde se midio.
# Uso: ./duplicacion.sh "05 06 07 08 09 10" [L=6] [W_INI=16] [W_MAX=262144] ["CONTROL"]
cd "$(dirname "$0")/.."
versiones=$1
largo=${2:-6}
w_ini=${3:-16}
w_max=${4:-262144}
control=$5
opt=${OPT:--O0}
dir=results/$(date +%Y-%m-%d_%H%M%S)_$(hostname)_duplicacion_${opt#-}
mkdir -p "$dir/bin" "$dir/puzles"
csv=$dir/duplicacion.csv
echo "version,W,L,busqueda_s,nodos,us_por_nodo,razon,tipo" > "$csv"

# Paso 1: compilar
for v in $versiones; do
  gcc $opt -o "$dir/bin/$v" ${v}_main.c
done

# Paso 2: por version, duplicar W y calcular el costo por nodo y la razon con el W anterior
for v in $versiones; do
  w=$w_ini
  anterior=""
  razones=""
  while [ $w -le $w_max ]; do
    p=$dir/puzles/W$w.txt
    if [ ! -f "$p" ]; then
      python3 experimentos/gen_big.py "$largo" "$w" 1 > "$p"
    fi
    "$dir/bin/$v" "$p" > "$dir/salida.csv"
    busqueda=$(awk -F , 'NR == 2 { print $9 }' "$dir/salida.csv")
    nodos=$(awk -F , 'NR == 2 { print $10 }' "$dir/salida.csv")
    costo=$(awk -v b="$busqueda" -v n="$nodos" 'BEGIN { printf "%.6f", b * 1000000 / n }')
    razon=""
    if [ -n "$anterior" ]; then
      razon=$(awk -v c="$costo" -v a="$anterior" 'BEGIN { printf "%.3f", c / a }')
      razones="$razones $razon"
    fi
    echo "$v,$w,$largo,$busqueda,$nodos,$costo,$razon,duplicacion" >> "$csv"
    echo "$v W=$w busqueda=${busqueda}s nodos=$nodos us/nodo=$costo razon=$razon"
    # Paso 3: regla de detencion con las ultimas 3 razones
    estable=$(echo "$razones" | awk '{ if (NF < 3) { print 0; exit }
      a = $(NF - 2); b = $(NF - 1); c = $NF
      mx = a; if (b > mx) mx = b; if (c > mx) mx = c
      mn = a; if (b < mn) mn = b; if (c < mn) mn = c
      print (mx - mn < 0.3) }')
    if [ "$estable" = 1 ]; then
      echo "$v: razon estable en W=$w"
      break
    fi
    anterior=$costo
    w=$((w * 2))
  done
  # Paso 4: puntos de control
  for w in $control; do
    p=$dir/puzles/W$w.txt
    if [ ! -f "$p" ]; then
      python3 experimentos/gen_big.py "$largo" "$w" 1 > "$p"
    fi
    "$dir/bin/$v" "$p" > "$dir/salida.csv"
    busqueda=$(awk -F , 'NR == 2 { print $9 }' "$dir/salida.csv")
    nodos=$(awk -F , 'NR == 2 { print $10 }' "$dir/salida.csv")
    costo=$(awk -v b="$busqueda" -v n="$nodos" 'BEGIN { printf "%.6f", b * 1000000 / n }')
    echo "$v,$w,$largo,$busqueda,$nodos,$costo,,control" >> "$csv"
    echo "$v W=$w (control) busqueda=${busqueda}s nodos=$nodos us/nodo=$costo"
  done
done
rm -rf "$dir/puzles"
echo "listo: $dir"
