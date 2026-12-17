#!/bin/sh
# Mide todos los experimentos. Se usa asi, desde la carpeta copiada del pendrive:
#   sh correr_todo.sh
# Se queda corriendo en segundo plano (unas 4 horas) aunque se cierre la terminal; no apagar el PC.
# Al terminar deja en esta carpeta el archivo resultados_<maquina>_<fecha>.tar.gz y el archivo terminado.
# Solo mide y guarda: las tablas y graficos se hacen despues, fuera de la U, con analisis/analizar.sh.
cd "$(dirname "$0")"

# Paso 0: relanzarse en segundo plano, guardando todo lo que se imprime en results/correr_todo.log
if [ "$1" != "segundo_plano" ]; then
  mkdir -p results
  nohup sh correr_todo.sh segundo_plano > results/correr_todo.log 2>&1 &
  echo "Medicion iniciada en segundo plano (unas 4 horas). No apagar el PC."
  echo "Avance: results/correr_todo.log"
  echo "Al terminar queda el archivo resultados_*.tar.gz en esta carpeta."
  exit 0
fi

# Paso 1: revisar la maquina (si algo falla queda anotado, pero se mide igual)
echo "inicio: $(date)"
echo "carga: $(uptime)"
echo "== Revision"
sh experimentos/revisar.sh

# Paso 2: los experimentos, uno tras otro (E2, E3 y E8 salen de estos datos al analizar)
echo "== E1: versiones"; sh experimentos/e1_versiones.sh
echo "== E4: orden de los sumandos"; sh experimentos/e4_orden.sh
echo "== E5: compilador"; sh experimentos/e5_compilador.sh
echo "== E6: costo por nodo"; sh experimentos/e6_costo_por_nodo.sh
echo "== E7: puzle maximo en 1 GB"; sh experimentos/e7_puzle_maximo.sh
echo "fin: $(date)"

# Paso 3: juntar los resultados en un solo archivo para llevarlos en el pendrive
tar czf "resultados_$(hostname)_$(date +%Y-%m-%d_%H%M).tar.gz" results
touch terminado
