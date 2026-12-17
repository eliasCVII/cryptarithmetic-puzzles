#!/bin/sh
# Genera aqui (no en la U) los puzles de los experimentos, para que en la U solo se midan.
#   Paso 1: E4: todas las permutaciones de los sumandos de los puzles del subconjunto con 2 a 5
#           sumandos (y el mapa linea -> puzle, permutacion, si es el orden original).
#   Paso 2: E6: puzles aleatorios (gen_big.py, L = 6, semilla 1) con W = 16, 32, ..., 262144.
#   Paso 3: E7: dos puzles aleatorios: max.txt, el mas grande que cabe en 1 GB con 10 (W_MAX, que se
#           busca antes en Linux con buscar_borde.sh), y mayor.txt, 1% mas grande. Quedan en
#           puzles/e7/ y se llevan en un pendrive (son demasiado grandes para el repositorio).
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
  python3 generar/gen_big.py 6 "$1" 1 > puzles/e7/max.txt
  python3 generar/gen_big.py 6 $(($1 + $1 / 100)) 1 > puzles/e7/mayor.txt
fi
ls -la puzles puzles/e6
