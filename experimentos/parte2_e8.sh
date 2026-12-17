#!/bin/sh
# Parte 2 (E8): niveles de optimizacion del compilador. Todas las versiones sobre el subconjunto
# con -O1, -O2 y -O3, 3 repeticiones (el nivel -O0 es la parte 1, E1).
cd "$(dirname "$0")/.."
for opt in -O1 -O2 -O3; do
  NOMBRE=e8 OPT=$opt ./bench.sh 3 "subconjunto.txt" 0*_main.c 10_main.c 11_main.c
done
