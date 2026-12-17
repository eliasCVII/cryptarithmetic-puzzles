#!/bin/sh
# Parte 1 (E1): todas las versiones sobre el subconjunto, -O0, 3 repeticiones.
cd "$(dirname "$0")/.."
NOMBRE=e1 ./bench.sh 3 "subconjunto.txt" 0*_main.c 10_main.c 11_main.c
