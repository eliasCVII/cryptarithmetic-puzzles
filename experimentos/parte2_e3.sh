#!/bin/sh
# Parte 2 (E3): factorial orden x poda con -O2 (la parte -O0 sale de E1).
cd "$(dirname "$0")/.."
OPT=-O2 ./bench.sh 3 "subconjunto.txt" 02_main.c 03_main.c 04_main.c 05_main.c
