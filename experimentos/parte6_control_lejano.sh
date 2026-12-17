#!/bin/sh
# Parte 6 (control lejano de E4/E6): resolver completo un puzle sintetico con W mucho mayor que los
# controles de E4 (262144 sumandos por defecto) con la version 10, para comprobar que la recta
# a*W + b sigue valiendo lejos de donde se ajusto. analizar.sh lo compara con la recta de E4.
# Reusa duplicacion.sh: repite la duplicacion de 10 (segundos) y luego mide el control.
# Uso: ./parte6_control_lejano.sh [W=262144]
cd "$(dirname "$0")/.."
NOMBRE=lejano ./experimentos/duplicacion.sh "10" 6 16 262144 "${1:-262144}"
