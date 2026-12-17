#!/usr/bin/env python3
# Genera puzles gigantes (cientos de millones de digitos) sin listas de Python.
# Igual que gen_long.py pero con bytes y suma por bloques: ~3 bytes de RAM por digito.
# Uso: ./gen_big.py L [W] [SEMILLA] > puzzle.txt
#   L: digitos por sumando, W: cantidad de sumandos (default 2)
import random
import sys

CH = 4000  # digitos por bloque, bajo el limite de int() de Python (4300)
STREAM_W = 1000000  # desde aqui se escribe sumando por sumando

L = int(sys.argv[1])
W = int(sys.argv[2]) if len(sys.argv) > 2 else 2
rng = random.Random(int(sys.argv[3]) if len(sys.argv) > 3 else 1)

perm = list(b"ABCDEFGHIJ")
rng.shuffle(perm)  # perm[d] = letra del digito d
to_digit = bytes(48 + b % 10 for b in range(256))
to_letter = bytes.maketrans(b"0123456789", bytes(perm))

# Muchos sumandos cortos (series de memoria): se escribe cada sumando apenas se genera,
# sin guardarlos. Mismas llamadas a rng en el mismo orden, asi la salida es identica.
if L <= CH and W > STREAM_W:
    out = sys.stdout.buffer
    total = 0
    seen = set()
    for i in range(W):
        n = bytearray(rng.randbytes(L).translate(to_digit))
        n[0] = 48 + rng.randrange(1, 10)
        total = total + int(n)
        if len(seen) < 10:
            seen.update(n)
        if i > 0:
            out.write(b"+")
        out.write(bytes(n).translate(to_letter))
    s = str(total).zfill(L).encode()
    seen.update(s)
    out.write(b"=" + s.translate(to_letter) + b"\n")
    if len(seen) < 10:
        sys.exit("no aparecen las 10 letras; usa otro L o semilla")
    sys.exit(0)

# sumandos como texto de digitos, el mas significativo distinto de 0
nums = []
for _ in range(W):
    n = bytearray(rng.randbytes(L).translate(to_digit))
    n[0] = 48 + rng.randrange(1, 10)
    nums.append(bytes(n))

# suma por bloques de CH digitos, de derecha a izquierda
blocks = []
carry = 0
mod = 10 ** CH
end = L
while end > 0:
    beg = max(0, end - CH)
    s = carry + sum(int(n[beg:end]) for n in nums)
    blocks.append(str(s % mod if beg > 0 else s).zfill(end - beg).encode())
    carry = s // mod if beg > 0 else 0
    end = beg
blocks.reverse()
total = b"".join(blocks)
del blocks

if L <= CH:  # autoverificacion con enteros de Python
    assert int(total) == sum(int(n) for n in nums)

words = [n.translate(to_letter) for n in nums]
total = total.translate(to_letter)
del nums
assert all(bytes([c]) in total or any(bytes([c]) in w for w in words) for c in perm), \
    "no aparecen las 10 letras; usa otro L o semilla"

out = sys.stdout.buffer
for i, w in enumerate(words):
    if i > 0:
        out.write(b"+")
    out.write(w)
out.write(b"=" + total + b"\n")
