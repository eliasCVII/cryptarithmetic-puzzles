#!/bin/sh
cd "$(dirname "$0")"

# lanzar en segundo plano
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

# puzle cuadrado maximo en 1 GB (n sumandos de n letras) 10_main solo lee y prepara cada puzle
for v in 00 01 09 10; do
  sed 's/found = solve_puzzle(p);/found = 0;/' ${v}_main.c > salida/${v}_prep.c
  gcc -O0 -I. -o salida/${v}_prep salida/${v}_prep.c
done
for p in c_menor c_max c_mayor; do
  echo "$(date +%H:%M) E7 $p"
  (ulimit -v 1048576; salida/10_prep $p.txt) > salida/$p.csv
  echo "estado $?" > salida/${p}_estado.txt
done

echo "$(date +%H:%M) E7 resolver c_max"
(ulimit -v 1048576; salida/10_O0 c_max.txt) > salida/c_max_resuelto.csv
echo "estado $?" > salida/c_max_resuelto_estado.txt

# 00 y 01 a 09 usan otra estructura
for v in 00 01 09; do
  for p in c_max_00a09 c_mayor_00a09; do
    echo "$(date +%H:%M) E7 version $v $p"
    (ulimit -v 1048576; salida/${v}_prep $p.txt) > salida/${p}_$v.csv
    echo "estado $?" > salida/${p}_${v}_estado.txt
  done
done

# el mismo puzle grande con 3 a 9 letras distintas
for k in 3 4 5 6 7 8 9; do
  echo "$(date +%H:%M) E8 c_max_k$k"
  (ulimit -v 1048576; salida/10_O0 c_max_k$k.txt) > salida/c_max_k${k}_resuelto.csv
  echo "estado $?" > salida/c_max_k${k}_resuelto_estado.txt
done

# gprof para cada version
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
