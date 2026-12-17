#!/usr/bin/env python3
# Elige el subconjunto de puzles para los experimentos desde entradas.txt (Cryptator).
#   1. Se dejan solo los puzles con 10 letras distintas (parametro fijo: arbol de igual tamano).
#   2. Cada puzle se ubica en una casilla segun W (sumandos) y L (largo de la palabra mas larga).
#      W se agrupa duplicando: 2-3, 4-7, 8-15, 16-31, 32+.  L: <=6, 7-8, >=9.
#   3. De cada casilla se toman POR_CASILLA puzles al azar (semilla fija), o todos si hay menos.
# Uso (desde la raiz del repositorio): ./generar/subconjunto.py [POR_CASILLA=20] > subconjunto.txt
import random
import sys

POR_CASILLA = int(sys.argv[1]) if len(sys.argv) > 1 else 20
GRUPOS_W = [(2, 3, "2-3"), (4, 7, "4-7"), (8, 15, "8-15"), (16, 31, "16-31"), (32, 10**9, "32+")]
GRUPOS_L = [(1, 6, "<=6"), (7, 8, "7-8"), (9, 10**9, ">=9")]

def grupo(valor, grupos):
    for desde, hasta, nombre in grupos:
        if desde <= valor <= hasta:
            return nombre

# Paso 1 y 2: casillas
casillas = {}
for linea in open("entradas.txt"):
    puzle = linea.strip()
    palabras = puzle.replace("=", "+").split("+")
    if len(set(puzle) - set("+=")) != 10:
        continue
    w = grupo(len(palabras) - 1, GRUPOS_W)
    l = grupo(max(len(p) for p in palabras), GRUPOS_L)
    casillas.setdefault((w, l), []).append(puzle)

# Paso 3: muestra por casilla
rng = random.Random(1)
for _, _, w in GRUPOS_W:
    for _, _, l in GRUPOS_L:
        grupo_casilla = casillas.get((w, l), [])
        elegidos = rng.sample(grupo_casilla, min(POR_CASILLA, len(grupo_casilla)))
        print(f"W {w:>5}  L {l:>3}: {len(elegidos):3d} de {len(grupo_casilla)}", file=sys.stderr)
        for p in elegidos:
            print(p)
