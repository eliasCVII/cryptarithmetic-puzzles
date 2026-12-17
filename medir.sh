#!/bin/sh
# medir.sh : compila todas las versiones, las corre con los puzles ya generados y guarda lo que imprimen.
# Solo mide: todo queda en la carpeta salida/ (programas compilados y un csv por corrida).
# Las tablas y graficos se hacen despues, en la casa, con analisis/analizar.sh.
# Uso (desde esta carpeta): sh medir.sh
# Sigue solo en segundo plano aunque se cierre la terminal. Al final aparece salida/fin.txt
cd "$(dirname "$0")"

# Paso 0: relanzarse en segundo plano y guardar el avance en salida/medir.log
if [ "$1" != "segundo_plano" ]; then
  mkdir -p salida
  nohup sh medir.sh segundo_plano > salida/medir.log 2>&1 &
  echo "Medicion iniciada en segundo plano (unas 3 horas). No apagar el PC."
  echo "Avance: salida/medir.log. Al terminar aparece salida/fin.txt"
  exit 0
fi

# Paso 1: anotar la maquina
date > salida/maquina.txt
uname -a >> salida/maquina.txt
gcc --version | head -n 1 >> salida/maquina.txt
grep -m 1 "model name" /proc/cpuinfo >> salida/maquina.txt
grep MemTotal /proc/meminfo >> salida/maquina.txt
uptime >> salida/maquina.txt

# Paso 2: compilar las versiones 00 a 11 con -O0, -O1, -O2 y -O3
for opt in O0 O1 O2 O3; do
  for v in 00 01 02 03 04 05 06 07 08 09 10 11; do
    gcc -$opt -o salida/${v}_$opt ${v}_main.c
  done
done

# Paso 3 (E1 y E5): cada version 3 veces con subconjunto.txt, con cada optimizacion
for opt in O0 O1 O2 O3; do
  for v in 00 01 02 03 04 05 06 07 08 09 10 11; do
    for i in 1 2 3; do
      echo "$(date +%H:%M) E1/E5 $opt version $v corrida $i"
      salida/${v}_$opt subconjunto.txt > salida/e1_${opt}_${v}_$i.csv
    done
  done
done

# Paso 4 (E4): la version 10 con todos los ordenes de los sumandos
echo "$(date +%H:%M) E4"
salida/10_O0 puzles/e4_permutaciones.txt > salida/e4_10.csv

# Paso 5 (E6): versiones 05 a 11 con puzles de W = 16 a 2048 sumandos y los controles 4096,
# 16384 y 65536; la 10 tambien con 262144 (control lejano)
for v in 05 06 07 08 09 10 11; do
  for w in 16 32 64 128 256 512 1024 2048 4096 16384 65536; do
    echo "$(date +%H:%M) E6 version $v W=$w"
    salida/${v}_O0 puzles/e6/W$w.txt > salida/e6_${v}_W$w.csv
  done
done
echo "$(date +%H:%M) E6 version 10 W=262144"
salida/10_O0 puzles/e6/W262144.txt > salida/e6_10_W262144.csv

# Paso 6: marcar el fin
date > salida/fin.txt
echo "$(date +%H:%M) fin"
