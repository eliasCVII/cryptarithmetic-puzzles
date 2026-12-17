#!/usr/bin/env python3
# Comprueba que la asignacion que imprimio un solver resuelve el puzle (aunque sea enorme).
# Recorre los sumandos uno por uno, sin guardarlos todos en memoria.
# Uso: ./verificar.py puzle.txt salida.csv   (imprime "verificada" o "incorrecta")
import re
import sys

texto = open(sys.argv[1]).read().strip()
fila = open(sys.argv[2]).read().splitlines()[1].split(",")
pares = fila[11].split()  # "A=3 B=7 ..."
a_digito = str.maketrans("".join(p[0] for p in pares), "".join(p[2] for p in pares))
izquierda, resultado = texto.split("=")
suma = 0
for m in re.finditer(r"[^+]+", izquierda):
    suma = suma + int(m.group().translate(a_digito))
print("verificada" if suma == int(resultado.translate(a_digito)) else "incorrecta")
