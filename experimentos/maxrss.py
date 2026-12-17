#!/usr/bin/env python3
# Corre un comando y escribe en stderr la memoria maxima que uso (ru_maxrss, en kB en Linux).
# Uso: ./maxrss.py programa argumentos...
import resource
import subprocess
import sys

subprocess.run(sys.argv[1:])
print("maxrss_kb", resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss, file=sys.stderr)
