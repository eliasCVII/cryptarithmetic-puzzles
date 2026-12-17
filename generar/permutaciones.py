#!/usr/bin/env python3
# Experimento del orden de los sumandos: escribe todas las permutaciones de los sumandos
# de cada puzle con W sumandos (W en la lista), dejando el resultado al final.
# Uso: ./generar/permutaciones.py subconjunto.txt "2 3 4 5" > permutaciones.txt 2> mapa.csv
#   permutaciones.txt: un puzle por linea (para el solver)
#   mapa.csv: linea,puzle,permutacion,original (original = 1 si es el orden del archivo)
import itertools
import sys

archivo = sys.argv[1]
ws = [int(w) for w in sys.argv[2].split()]
print("linea,puzle,permutacion,original", file=sys.stderr)
linea = 0
for puzle, texto in enumerate(open(archivo), start=1):
    izquierda, resultado = texto.strip().split("=")
    sumandos = izquierda.split("+")
    if len(sumandos) not in ws:
        continue
    for k, orden in enumerate(itertools.permutations(sumandos), start=1):
        linea = linea + 1
        print("+".join(orden) + "=" + resultado)
        print(f"{linea},{puzle},{k},{int(list(orden) == sumandos)}", file=sys.stderr)
