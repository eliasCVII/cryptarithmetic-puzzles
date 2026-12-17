#!/bin/sh
# Parte 2: E1 repetido con -O2 (todas las versiones). Sirve para ver cuanto de cada mejora
# sobrevive cuando el compilador optimiza; de aqui sale tambien la parte -O2 de E3 (02 a 05).
cd "$(dirname "$0")/.."
NOMBRE=e1 OPT=-O2 ./bench.sh 3 "subconjunto.txt" 0*_main.c 10_main.c 11_main.c
