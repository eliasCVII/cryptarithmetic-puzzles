#!/bin/sh
# Parte 4 (E4): costo por nodo al duplicar W, con puntos de control lejos del ajuste.
cd "$(dirname "$0")/.."
NOMBRE=e4 ./experimentos/duplicacion.sh "05 06 07 08 09 10 11" 6 16 262144 "4096 16384 65536"
