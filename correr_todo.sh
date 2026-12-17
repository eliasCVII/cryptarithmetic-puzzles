#!/bin/sh
# Corre las partes 0 a 7 en orden, una tras otra, para que no compitan por la CPU.
# Si la revision (parte 0) falla, no se mide nada. Cada parte tambien se puede correr sola.
# (E2 y E6 no corren nada: se calculan en analizar.sh con los datos de E1, E4 y E5.)
cd "$(dirname "$0")"
echo "inicio: $(date)"
echo "== Parte 0: revision"
./experimentos/parte0_revisar.sh || exit 1
echo "== Parte 1: E1"; ./experimentos/parte1_e1.sh
echo "== Parte 2: E1 con -O2 (y E3)"; ./experimentos/parte2_o2.sh
echo "== Parte 3: E7"; ./experimentos/parte3_e7.sh
echo "== Parte 4: E4"; ./experimentos/parte4_e4.sh
echo "== Parte 5: E5"; ./experimentos/parte5_e5.sh
echo "== Parte 6: control lejano"; ./experimentos/parte6_control_lejano.sh
echo "== Parte 7: niveles de optimizacion"; ./experimentos/parte7_niveles.sh
echo "fin: $(date)"
touch terminado
