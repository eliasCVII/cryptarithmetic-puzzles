#!/bin/sh
# Parte 0: revisar que la maquina tiene lo necesario antes de medir.
#   1. Herramientas: gcc, python3 (>= 3.9 para gen_big.py), awk.
#   2. Memoria libre y disco para E5 (~2 GB de cada uno).
#   3. Prueba rapida: compilar todas las versiones sin advertencias y comprobar que
#      los nodos con literatura.txt son los esperados (los nodos no dependen de la maquina).
cd "$(dirname "$0")/.."
error=0

# Paso 1: herramientas
for h in gcc python3 awk sort; do
  if ! command -v $h > /dev/null; then
    echo "FALTA: $h"
    error=1
  fi
done
gcc --version | head -n 1
python3 -c 'import sys; v = sys.version_info; print("python", sys.version.split()[0]); sys.exit(0 if v >= (3, 9) else 1)' || { echo "FALTA: python >= 3.9"; error=1; }
awk 'BEGIN { printf "awk: %.0f (debe decir 2321551389)\n", 2321551389 }'

# Paso 2: memoria y disco (Linux)
if [ -r /proc/meminfo ]; then
  libre=$(awk '/MemAvailable/ { print int($2 / 1024) }' /proc/meminfo)
  echo "memoria disponible: $libre MB"
  [ "$libre" -ge 2048 ] || { echo "AVISO: menos de 2 GB libres, E5 puede fallar"; error=1; }
fi
disco=$(df -m . | awk 'NR == 2 { print $4 }')
echo "disco libre: $disco MB"
[ "$disco" -ge 2048 ] || { echo "AVISO: menos de 2 GB de disco, E5 puede fallar"; error=1; }

# Paso 3: prueba rapida con literatura.txt
mkdir -p results/revision
for v in 00 01 02 03 04 05 06 07 08 09 10 11; do
  if ! gcc -Wall -O0 -o results/revision/$v ${v}_main.c 2> results/revision/$v.txt || [ -s results/revision/$v.txt ]; then
    echo "ERROR o advertencia al compilar $v:"
    cat results/revision/$v.txt
    error=1
  fi
  nodos=$(./results/revision/$v literatura.txt | awk -F , 'NR > 1 { s = s + $10 } END { printf "%.0f", s }')
  esperado=$(awk -F , -v v="$v" '$1 == v { print $2 }' experimentos/esperado_literatura.csv)
  if [ "$nodos" = "$esperado" ]; then
    echo "$v ok ($nodos nodos)"
  else
    echo "$v DISTINTO: $nodos nodos, se esperaban $esperado"
    error=1
  fi
done
rm -rf results/revision

if [ $error -eq 0 ]; then
  echo "TODO OK: se puede medir"
else
  echo "HAY PROBLEMAS: revisar antes de medir"
fi
exit $error
