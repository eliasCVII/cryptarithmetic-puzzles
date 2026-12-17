#!/usr/bin/env python3
# Agranda un puzle de Cryptator repitiendo sus sumandos K veces y escribe el nuevo resultado
# con las mismas letras. Con 10 letras distintas todo digito tiene su letra, asi que la nueva
# suma siempre se puede escribir, y la asignacion original sigue siendo una solucion.
# Uso: ./escalar.py "TOMATO+VIOLET=OLDLACE" "O=1 T=2 E=3 C=5 A=7 L=0 M=9 I=4 D=6 V=8" K > puzle.txt
import sys

puzle, asignacion, k = sys.argv[1], sys.argv[2], int(sys.argv[3])
digito = {par[0]: par[2] for par in asignacion.split()}
letra = {d: c for c, d in digito.items()}
izquierda, resultado = puzle.split("=")
sumandos = izquierda.split("+")


def valor(palabra):
    return int("".join(digito[c] for c in palabra))


assert len(letra) == 10, "el puzle debe tener 10 letras distintas"
assert sum(valor(s) for s in sumandos) == valor(resultado), "la asignacion no resuelve el puzle"
total = sum(valor(s) for s in sumandos) * k

# se escribe por bloques para no armar en memoria una lista de millones de palabras
una_copia = "+".join(sumandos)
escritas = 0
while escritas < k:
    n = min(100000, k - escritas)
    sys.stdout.write("+".join([una_copia] * n))
    escritas = escritas + n
    sys.stdout.write("+" if escritas < k else "=")
sys.stdout.write("".join(letra[d] for d in str(total)) + "\n")
