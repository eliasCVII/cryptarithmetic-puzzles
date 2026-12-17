#!/bin/sh
# Genera aqui (no en la U) los puzles de los experimentos, para que en la U solo se midan.
#   Paso 1: E4: todas las permutaciones de los sumandos de los puzles del subconjunto con 2 a 5
#           sumandos (y el mapa linea -> puzle, permutacion, si es el orden original).
#   Paso 2: E6: puzles aleatorios (gen_big.py, L = 6, semilla 1) con W = 16, 32, ..., 262144.
#   Paso 3: E7: puzles aleatorios alrededor de W_MAX (el mas grande que cabe en 1 GB con 10, que se
#           busca antes en Linux con buscar_borde.sh): 98%, 99% y 100% de W_MAX (por si en el PC de
#           la U cabe algo menos) y 101% (no deberia caber). Quedan en puzles/e7/W<W>.txt.
# subconjunto.txt ya esta generado: ./generar/subconjunto.py 20 > subconjunto.txt
# Uso: ./generar/generar_puzles.sh [W_MAX]   (sin W_MAX no se hace el paso 3)
cd "$(dirname "$0")/.."

# Paso 1: E4
python3 generar/permutaciones.py subconjunto.txt "2 3 4 5" > puzles/e4_permutaciones.txt 2> puzles/e4_mapa.csv

# Paso 2: E6
mkdir -p puzles/e6
w=16
while [ $w -le 262144 ]; do
  python3 generar/gen_big.py 6 $w 1 > puzles/e6/W$w.txt
  w=$((w * 2))
done

# Paso 3: E7
if [ -n "$1" ]; then
  mkdir -p puzles/e7
  for pct in 98 99 100 101; do
    w=$(($1 * pct / 100))
    python3 generar/gen_big.py 6 $w 1 > puzles/e7/W$w.txt
  done
fi
ls -la puzles puzles/e6
