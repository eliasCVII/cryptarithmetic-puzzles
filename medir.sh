#!/bin/sh
cd "$(dirname "$0")"

# lanzar en segundo plano
if [ "$1" != "segundo_plano" ]; then
  mkdir -p salida_1 salida_2
  nohup sh medir.sh segundo_plano > salida_1/medir.log 2>&1 &
  echo "salida_1/medir.log. cada carpeta termina cuando se crea su fin.txt"
  exit 0
fi

# datos pc
date > salida_1/maquina.txt
uname -a >> salida_1/maquina.txt
gcc --version | head -n 1 >> salida_1/maquina.txt
grep -m 1 "model name" /proc/cpuinfo >> salida_1/maquina.txt
grep MemTotal /proc/meminfo >> salida_1/maquina.txt
uptime >> salida_1/maquina.txt

# compila todos los main con -O0, -O1, -O2 y -O3
for opt in O0 O1 O2 O3; do
  for v in 00 01 02 03 04 05 06 07 08 09 10; do
    gcc -$opt -o salida_1/${v}_$opt ${v}_main.c
  done
done

# corre el subconjunto de puzles 3 veces por binario
for opt in O0 O1 O2 O3; do
  for v in 00 01 02 03 04 05 06 07 08 09 10; do
    for i in 1 2 3; do
      echo "$(date +%H:%M) E1/E5 $opt version $v corrida $i"
      salida_1/${v}_$opt subconjunto.txt > salida_1/e1_${opt}_${v}_$i.csv
    done
  done
done

# prueba de permuitacion de sumandos
for v in 00 01 02 03 04 05 06 07 08 09 10; do
  echo "$(date +%H:%M) E4 version $v"
  salida_1/${v}_O0 e4_permutaciones.txt > salida_1/e4_$v.csv
done

# puzle cuadrado maximo en 1 GB (n sumandos de n letras) 10_prep solo lee y prepara cada puzle
sed 's/found = solve_puzzle(p);/found = 0;/' 10_main.c > salida_1/10_prep.c
gcc -O0 -I. -o salida_1/10_prep salida_1/10_prep.c
for p in c_menor c_max c_mayor; do
  echo "$(date +%H:%M) E7 $p"
  (ulimit -v 1048576; salida_1/10_prep $p.txt) > salida_1/$p.csv
  echo "estado $?" > salida_1/${p}_estado.txt
done

echo "$(date +%H:%M) E7 resolver c_max"
(ulimit -v 1048576; salida_1/10_O0 c_max.txt) > salida_1/c_max_resuelto.csv
estado=$?
echo "estado $estado" > salida_1/c_max_resuelto_estado.txt

# si c_max no cabe o falla, se resuelve c_menor
if [ $estado -ne 0 ]; then
  echo "$(date +%H:%M) E7 resolver c_menor"
  (ulimit -v 1048576; salida_1/10_O0 c_menor.txt) > salida_1/c_menor_resuelto.csv
  echo "estado $?" > salida_1/c_menor_resuelto_estado.txt
fi

# la forma de los 263 puzles del subconjunto con 1 a 10 letras distintas
for k in 1 2 3 4 5 6 7 8 9 10; do
  echo "$(date +%H:%M) E8 k=$k"
  for v in 00 01 02 03 04 05 06 07 08 09 10; do
    salida_1/${v}_O0 e8_k$k.txt > salida_1/e8_${v}_k$k.csv
  done
done

# gprof para cada version
for v in 00 01 02 03 04 05 06 07 08 09 10; do
  echo "$(date +%H:%M) perfil version $v"
  gcc -O0 -pg -o salida_1/${v}_pg ${v}_main.c
  salida_1/${v}_pg subconjunto.txt > salida_1/perfil_$v.csv
  gprof -b salida_1/${v}_pg gmon.out > salida_1/perfil_$v.txt
  rm gmon.out
done

# E10: mas sumandos (palabras de 6 letras), 10 puzles por tamano
for w in 10 100 1000 5000; do
  for v in 00 01 02 03 04 05 06 07 08 09 10; do
    echo "$(date +%H:%M) E10 sumandos $w version $v"
    salida_1/${v}_O0 serie_sumandos_$w.txt > salida_1/e10_${v}_$w.csv
    echo "estado $?" > salida_1/e10_${v}_${w}_estado.txt
  done
done

# E11: palabras mas largas (2 sumandos), 10 puzles por tamano
for l in 10 100 1000 10000 100000 1000000; do
  for v in 00 01 02 03 04 05 06 07 08 09 10; do
    echo "$(date +%H:%M) E11 largo $l version $v"
    salida_1/${v}_O0 serie_largo_$l.txt > salida_1/e11_${v}_$l.csv
    echo "estado $?" > salida_1/e11_${v}_${l}_estado.txt
  done
done

# fin de salida_1
date > salida_1/fin.txt

# E9: los 36142 puzles de cryptator, una vez por version
for v in 00 01 02 03 04 05 06 07 08 09 10; do
  echo "$(date +%H:%M) E9 version $v"
  salida_1/${v}_O0 cryptator.txt > salida_2/e9_$v.csv
  echo "estado $?" > salida_2/e9_${v}_estado.txt
done

# c_max (23140 x 23140) resuelto por todas las versiones, de la mas rapida a la mas lenta
for v in 10 09 08 07 06 05 04 03 02 01 00; do
  echo "$(date +%H:%M) c_max version $v"
  (ulimit -v 1048576; salida_1/${v}_O0 c_max.txt) > salida_2/c_max_todas_$v.csv
  echo "estado $?" > salida_2/c_max_todas_${v}_estado.txt
done

# fin
date > salida_2/fin.txt
echo "$(date +%H:%M) fin"
