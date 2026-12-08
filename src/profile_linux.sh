#!/bin/sh
# Perfil de CPU en Linux con GNU gprof.
# Compila con -pg, corre el programa (deja gmon.out) y guarda el reporte de gprof:
# perfil plano por funcion (con conteo de llamadas) y perfil plano por linea (-l).
# Uso: ./profile_linux.sh file.c PUZZLES [REPETICIONES]
#   REPETICIONES: cuantas veces se concatena el archivo de puzles (default 40),
#   para tener una corrida de varios segundos y suficientes muestras.
# En Mac usar ./profile_mac.sh (gprof no existe en macOS).

set -e
cd "$(dirname "$0")"

if [ $# -lt 2 ]; then
  echo "Usage: $0 file.c PUZZLES [REPS]"
  exit 1
fi
src=$1
puzzles=$2
reps=${3:-40}
ver=$(basename "$src" .c)
tmp=$(mktemp -d)
mkdir -p out results

gcc -pg -g -O0 -o "out/prof_$ver" "$src"
i=0
while [ "$i" -lt "$reps" ]; do
  cat "$puzzles" >> "$tmp/puzzles.txt"
  i=$((i + 1))
done

# gmon.out se escribe en el directorio actual al terminar el programa
bin=$(pwd)/out/prof_$ver
(cd "$tmp" && "$bin" puzzles.txt count > /dev/null)

out=results/$(date +%Y-%m-%d_%H%M%S)_profile_$ver.txt
{
  echo "# perfil gprof $ver  ($puzzles x $reps)  $(hostname)  $(gcc --version | head -n 1)  -O0 -g -pg"
  echo
  echo "== Por funcion"
  gprof -b -p "out/prof_$ver" "$tmp/gmon.out"
  echo
  echo "== Por linea"
  gprof -b -l -p "out/prof_$ver" "$tmp/gmon.out"
} > "$out"
# datos crudos + el binario exacto con que se generaron
# releer: gprof -b -l -p $raw/prof_$ver $raw/gmon.out
raw=${out%.txt}_raw
mkdir -p "$raw"
mv "$tmp/gmon.out" "$raw/"
cp "out/prof_$ver" "$raw/"
rm -rf "$tmp"
cat "$out"
echo "saved: $out $raw/"
