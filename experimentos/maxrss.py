#!/usr/bin/env python3
# Corre un comando, escribe en stderr la memoria maxima que uso (ru_maxrss, en kB en Linux)
# y termina con el mismo codigo de salida que el comando.
# Uso: ./maxrss.py programa argumentos...
import resource
import subprocess
import sys

resultado = subprocess.run(sys.argv[1:])
print("maxrss_kb", resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss, file=sys.stderr)
sys.exit(resultado.returncode)
