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

# puzle cuadrado maximo en 1 GB (n sumandos de n letras) 10_prep solo lee y prepara cada puzle
sed 's/found = solve_puzzle(p);/found = 0;/' 10_main.c > salida/10_prep.c
gcc -O0 -I. -o salida/10_prep salida/10_prep.c
for p in c_menor c_max c_mayor; do
  echo "$(date +%H:%M) E7 $p"
  (ulimit -v 1048576; salida/10_prep $p.txt) > salida/$p.csv
  echo "estado $?" > salida/${p}_estado.txt
done

echo "$(date +%H:%M) E7 resolver c_max"
(ulimit -v 1048576; salida/10_O0 c_max.txt) > salida/c_max_resuelto.csv
estado=$?
echo "estado $estado" > salida/c_max_resuelto_estado.txt

# si c_max no cabe o falla, se resuelve c_menor
if [ $estado -ne 0 ]; then
  echo "$(date +%H:%M) E7 resolver c_menor"
  (ulimit -v 1048576; salida/10_O0 c_menor.txt) > salida/c_menor_resuelto.csv
  echo "estado $?" > salida/c_menor_resuelto_estado.txt
fi

# la forma de los 263 puzles del subconjunto con 1 a 10 letras distintas
for k in 1 2 3 4 5 6 7 8 9 10; do
  echo "$(date +%H:%M) E8 k=$k"
  for v in 00 01 02 03 04 05 06 07 08 09 10; do
    salida/${v}_O0 e8_k$k.txt > salida/e8_${v}_k$k.csv
  done
done

# gprof para cada version
for v in 00 01 02 03 04 05 06 07 08 09 10; do
  echo "$(date +%H:%M) perfil version $v"
  gcc -O0 -pg -o salida/${v}_pg ${v}_main.c
  salida/${v}_pg subconjunto.txt > salida/perfil_$v.csv
  gprof -b salida/${v}_pg gmon.out > salida/perfil_$v.txt
  rm gmon.out
done

# E10: mas sumandos (palabras de 6 letras), 10 puzles por tamano
for w in 10 100 1000 5000; do
  for v in 00 01 02 03 04 05 06 07 08 09 10; do
    echo "$(date +%H:%M) E10 sumandos $w version $v"
    salida/${v}_O0 serie_sumandos_$w.txt > salida/e10_${v}_$w.csv
    echo "estado $?" > salida/e10_${v}_${w}_estado.txt
  done
done

# E11: palabras mas largas (2 sumandos), 10 puzles por tamano
for l in 10 100 1000 10000 100000 1000000; do
  for v in 00 01 02 03 04 05 06 07 08 09 10; do
    echo "$(date +%H:%M) E11 largo $l version $v"
    salida/${v}_O0 serie_largo_$l.txt > salida/e11_${v}_$l.csv
    echo "estado $?" > salida/e11_${v}_${l}_estado.txt
  done
done

# E9: los 36142 puzles de cryptator, una vez por version
for v in 00 01 02 03 04 05 06 07 08 09 10; do
  echo "$(date +%H:%M) E9 version $v"
  salida/${v}_O0 cryptator.txt > salida/e9_$v.csv
  echo "estado $?" > salida/e9_${v}_estado.txt
done

# c_max (23140 x 23140) resuelto por todas las versiones, de la mas rapida a la mas lenta
for v in 10 09 08 07 06 05 04 03 02 01 00; do
  echo "$(date +%H:%M) c_max version $v"
  (ulimit -v 1048576; salida/${v}_O0 c_max.txt) > salida/c_max_todas_$v.csv
  echo "estado $?" > salida/c_max_todas_${v}_estado.txt
done

# fin
date > salida/fin.txt
echo "$(date +%H:%M) fin"
