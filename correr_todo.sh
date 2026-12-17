#!/bin/sh
# Corre los experimentos E1 a E5 en orden, uno tras otro, para que no compitan por la CPU.
# (E2 y E6 no corren nada: se calculan con los datos de E1, E4 y E5.)
cd "$(dirname "$0")"
echo "inicio: $(date)"
echo "== E1: todas las versiones sobre el subconjunto, -O0, 3 repeticiones"
./bench.sh 3 "subconjunto.txt" 0*_main.c 10_main.c
echo "== E3: factorial orden x poda, -O2 (el -O0 sale de E1)"
OPT=-O2 ./bench.sh 3 "subconjunto.txt" 02_main.c 03_main.c 04_main.c 05_main.c
echo "== E4: costo por nodo al duplicar W"
./experimentos/duplicacion.sh "05 06 07 08 09 10" 6 16 262144
echo "== E5: memoria hasta 1 GB"
./experimentos/memoria.sh "00 01 04 10" 6 1024
echo "fin: $(date)"
touch terminado
