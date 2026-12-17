#!/bin/sh
# Revisar que la maquina tiene lo necesario antes de medir.
#   1. Herramientas: gcc, python3 (para maxrss.py y verificar.py), awk.
#   2. Memoria libre y disco para E7 (~2 GB de cada uno).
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
python3 --version
awk 'BEGIN { printf "awk: %.0f (debe decir 2321551389)\n", 2321551389 }'

# Paso 2: memoria y disco (Linux)
if [ -r /proc/meminfo ]; then
  libre=$(awk '/MemAvailable/ { print int($2 / 1024) }' /proc/meminfo)
  echo "memoria disponible: $libre MB"
  [ "$libre" -ge 2048 ] || { echo "AVISO: menos de 2 GB libres, E7 puede fallar"; error=1; }
fi
disco=$(df -m . | awk 'NR == 2 { print $4 }')
echo "disco libre: $disco MB"
[ "$disco" -ge 2048 ] || { echo "AVISO: menos de 2 GB de disco, E7 puede fallar"; error=1; }

# Paso 2b: los puzles generados antes (E4 y E6 en el repositorio; E7 copiados del pendrive)
for f in puzles/e4_permutaciones.txt puzles/e6/W262144.txt puzles/e7/max.txt puzles/e7/mayor.txt; do
  if [ ! -f "$f" ]; then
    echo "FALTA: $f (los de puzles/e7/ se copian del pendrive)"
    error=1
  fi
done

# Paso 3: prueba rapida con literatura.txt
mkdir -p results/revision
for v in 00 01 02 03 04 05 06 07 08 09 10 11; do
  if ! gcc -Wall -O0 -o results/revision/$v ${v}_main.c 2> results/revision/$v.txt || [ -s results/revision/$v.txt ]; then
    echo "ERROR o advertencia al compilar $v:"
    cat results/revision/$v.txt
    error=1
  fi
  nodos=$(./results/revision/$v literatura.txt | awk -F , 'NR > 1 { s = s + $10 } END { printf "%.0f", s }')
  # nodos esperados con literatura.txt (medidos al escribir las versiones)
  nodos_esperados="00:19231778 01:19231778 02:19231778 03:14871054 04:12589466 05:14915 06:7064 07:7064 08:7064 09:7064 10:7064 11:7064"
  esperado=$(echo "$nodos_esperados" | tr ' ' '\n' | awk -F : -v v="$v" '$1 == v { print $2 }')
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
