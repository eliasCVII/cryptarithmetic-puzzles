#!/bin/sh
# Parte 4 (E4): costo por nodo al duplicar W, con puntos de control lejos del ajuste.
#   Paso 1: versiones 05 a 11 con -O0 (las mejoras del algoritmo, sin el compilador).
#   Paso 2: versiones finales 10 y 11 con -O2 (lo que se usaria en la practica).
cd "$(dirname "$0")/.."
NOMBRE=e4 ./experimentos/duplicacion.sh "05 06 07 08 09 10 11" 6 16 262144 "4096 16384 65536"
NOMBRE=e4 OPT=-O2 ./experimentos/duplicacion.sh "10 11" 6 16 262144 "4096 16384 65536"
