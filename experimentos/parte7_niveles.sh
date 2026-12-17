#!/bin/sh
# Parte 7: niveles de optimizacion del compilador (-O0 a -O3) con las versiones finales 10 y 11.
cd "$(dirname "$0")/.."
for opt in -O0 -O1 -O2 -O3; do
  NOMBRE=niveles OPT=$opt ./bench.sh 3 "subconjunto.txt" 10_main.c 11_main.c
done
