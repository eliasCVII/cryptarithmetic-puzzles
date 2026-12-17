#!/bin/sh
# E1: todas las versiones sobre el subconjunto, -O0, 3 repeticiones.
# De estos mismos datos salen E2 (por cajon) y E3 (orden x poda).
cd "$(dirname "$0")/.."
NOMBRE=e1 sh bench.sh 3 "subconjunto.txt" 0*_main.c 10_main.c 11_main.c
