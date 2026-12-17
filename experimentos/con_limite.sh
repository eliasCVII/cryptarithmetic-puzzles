#!/bin/sh
# Corre un programa con un limite real de memoria virtual (ulimit -v, en kB).
# Si el programa pide mas, la reserva falla y el programa termina con error.
# Uso: ./con_limite.sh KB programa argumentos...
ulimit -v "$1"
shift
exec "$@"
