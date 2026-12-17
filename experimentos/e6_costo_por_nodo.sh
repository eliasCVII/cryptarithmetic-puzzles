#!/bin/sh
# E6: costo por nodo al duplicar W (puzles aleatorios de gen_big.py, L = 6).
#   Paso 1: versiones 05 a 11; se duplica W hasta que la razon sea >= 1.8 dos veces seguidas,
#           y luego se miden los puntos de control 4096, 16384 y 65536.
#   Paso 2: control lejano: la version 10 con W = 262144, para comprobar que la recta a*W + b
#           sigue valiendo lejos de donde se ajusto (se compara con la recta del paso 1 al analizar).
cd "$(dirname "$0")/.."
NOMBRE=e6 sh experimentos/duplicacion.sh "05 06 07 08 09 10 11" 6 16 262144 "4096 16384 65536"
NOMBRE=lejano sh experimentos/duplicacion.sh "10" 6 16 262144 "262144"
