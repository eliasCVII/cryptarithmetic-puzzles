#!/bin/sh
# Corre todos los experimentos en orden, uno tras otro, para que no compitan por la CPU.
# Si la revision falla, no se mide nada. Cada experimento tambien se puede correr solo.
# Solo guarda los resultados en results/. Las tablas y graficos se hacen despues, fuera de
# la U, con analisis/analizar.sh (E2, E3 y E8 no corren nada: salen de los datos de E1, E6 y E7).
cd "$(dirname "$0")"
echo "inicio: $(date)"
echo "== Revision"
./experimentos/revisar.sh || exit 1
echo "== E1: versiones"; ./experimentos/e1_versiones.sh
echo "== E4: orden de los sumandos"; ./experimentos/e4_orden.sh
echo "== E5: compilador"; ./experimentos/e5_compilador.sh
echo "== E6: costo por nodo"; ./experimentos/e6_costo_por_nodo.sh
echo "== E7: puzle maximo en 1 GB"; ./experimentos/e7_puzle_maximo.sh
echo "fin: $(date)"
touch terminado
