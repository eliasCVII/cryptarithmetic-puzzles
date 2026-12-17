#!/bin/sh
cd "$(dirname "$0")"

# Paso 0: relanzarse en segundo plano y guardar el avance en salida/medir.log
if [ "$1" != "segundo_plano" ]; then
  mkdir -p salida
  nohup sh medir.sh segundo_plano > salida/medir.log 2>&1 &
  echo "salida/medir.log. termina cuando salida/fin.txt se crea"
  exit 0
fi

# datos pc
date > salida/maquina.txt
uname -a >> salida/maquina.txt
gcc --version | head -n 1 >> salida/maquina.txt
grep -m 1 "model name" /proc/cpuinfo >> salida/maquina.txt
grep MemTotal /proc/meminfo >> salida/maquina.txt
uptime >> salida/maquina.txt

# compila todos los main con -O0, -O1, -O2 y -O3
for opt in O0 O1 O2 O3; do
  for v in 00 01 02 03 04 05 06 07 08 09 10; do
    gcc -$opt -o salida/${v}_$opt ${v}_main.c
  done
done

# corre el subconjunto de puzles 3 veces por binario
for opt in O0 O1 O2 O3; do
  for v in 00 01 02 03 04 05 06 07 08 09 10; do
    for i in 1 2 3; do
      echo "$(date +%H:%M) E1/E5 $opt version $v corrida $i"
      salida/${v}_$opt subconjunto.txt > salida/e1_${opt}_${v}_$i.csv
    done
  done
done

# prueba de permuitacion de sumandos
echo "$(date +%H:%M) E4"
salida/10_O0 e4_permutaciones.txt > salida/e4_10.csv

# costo por nodo: de 16 a 2048 para la recta, 4096 a 262144 para comprobarla
for w in 16 32 64 128 256 512 1024 2048 4096 16384 65536 262144; do
  echo "$(date +%H:%M) E6 W=$w"
  salida/10_O0 e6_W$w.txt > salida/e6_10_W$w.csv
done

# puzle maximo de 10 en 1 GB: solo lee y prepara el puzle (sin buscar), con un limite real de
# memoria (ulimit -v). e7_max deberia caber (estado 0) y e7_mayor, apenas mas grande, no.
sed 's/found = solve_puzzle(p);/found = 0;/' 10_main.c > salida/10_prep.c
gcc -O0 -I. -o salida/10_prep salida/10_prep.c
for p in e7_max e7_mayor; do
  echo "$(date +%H:%M) E7 $p"
  (ulimit -v 1048576; salida/10_prep $p.txt) > salida/$p.csv
  echo "estado $?" > salida/${p}_estado.txt
done

# perfil (gprof): cada version compilada con -pg corre una vez el subconjunto; el informe dice
# cuanto tiempo se fue en cada funcion y cuantas veces se llamo. Estas corridas no miden tiempos.
for v in 00 01 02 03 04 05 06 07 08 09 10; do
  echo "$(date +%H:%M) perfil version $v"
  gcc -O0 -pg -o salida/${v}_pg ${v}_main.c
  salida/${v}_pg subconjunto.txt > salida/perfil_$v.csv
  gprof -b salida/${v}_pg gmon.out > salida/perfil_$v.txt
  rm gmon.out
done

# fin
date > salida/fin.txt
echo "$(date +%H:%M) fin"
