#!/bin/sh
# E5: niveles de optimizacion del compilador. Todas las versiones sobre el subconjunto
# con -O1, -O2 y -O3, 3 repeticiones (el nivel -O0 es E1).
cd "$(dirname "$0")/.."
for opt in -O1 -O2 -O3; do
  NOMBRE=e5 OPT=$opt sh bench.sh 3 "subconjunto.txt" 0*_main.c 10_main.c 11_main.c
done
