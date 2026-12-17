#!/bin/sh
# Arma la carpeta que se lleva en el pendrive: solo lo necesario para medir en la U
# (programas, scripts de experimentos y puzles ya generados, incluidos los de puzles/e7/).
# Uso: sh generar/armar_pendrive.sh DESTINO   (por ejemplo /Volumes/PENDRIVE/criptoaritmetica)
cd "$(dirname "$0")/.."
destino=$1
mkdir -p "$destino/experimentos" "$destino/puzles"
cp LEEME.txt correr_todo.sh bench.sh utilidades.h literatura.txt subconjunto.txt 0*_main.c 1*_main.c "$destino/"
cp experimentos/*.sh experimentos/*.py "$destino/experimentos/"
cp -R puzles/e4_mapa.csv puzles/e4_permutaciones.txt puzles/e6 puzles/e7 "$destino/puzles/"
ls "$destino" "$destino/puzles/e7"
du -sh "$destino"
