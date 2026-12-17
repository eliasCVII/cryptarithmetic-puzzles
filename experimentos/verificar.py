#!/usr/bin/env python3
# Comprueba que la asignacion que imprimio un solver resuelve el puzle (aunque sea enorme).
# Uso: ./verificar.py puzle.txt salida.csv   (imprime "verificada" o "incorrecta")
import collections
import re
import sys

texto = open(sys.argv[1]).read().strip()
fila = open(sys.argv[2]).read().splitlines()[1].split(",")
digito = {par[0]: par[2] for par in fila[11].split()}
izquierda, resultado = texto.split("=")
# cuantas veces aparece cada sumando distinto (sin armar una lista con todos)
veces = collections.Counter(m.group() for m in re.finditer(r"[^+]+", izquierda))


def valor(palabra):
    return int("".join(digito[c] for c in palabra))


suma = sum(n * valor(palabra) for palabra, n in veces.items())
print("verificada" if suma == valor(resultado) else "incorrecta")
