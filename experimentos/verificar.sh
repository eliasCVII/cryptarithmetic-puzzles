#!/bin/sh
# Comprueba que la asignacion que imprimio un solver resuelve el puzle (aunque sea enorme).
# Recorre los sumandos uno por uno con awk. Los valores son exactos mientras la suma sea menor
# que 2^53 (con palabras de 6 letras alcanza para mas de mil millones de sumandos).
# Uso: sh experimentos/verificar.sh puzle.txt salida.csv   (imprime "verificada" o "incorrecta")
asignacion=$(awk -F , 'NR == 2 { print $12 }' "$2")
awk -v asignacion="$asignacion" '
  function valor(palabra,   i, v) {
    v = 0
    for (i = 1; i <= length(palabra); i = i + 1)
      v = v * 10 + digito[substr(palabra, i, 1)]
    return v
  }
  BEGIN {
    RS = "+"
    n = split(asignacion, pares, " ")
    for (i = 1; i <= n; i = i + 1)
      digito[substr(pares[i], 1, 1)] = substr(pares[i], 3, 1)
  }
  {
    if (index($0, "=") > 0) {
      split($0, partes, "=")
      sub(/[\r\n]+$/, "", partes[2])
      suma = suma + valor(partes[1])
      resultado = valor(partes[2])
    } else {
      suma = suma + valor($0)
    }
  }
  END {
    if (suma == resultado) print "verificada"; else print "incorrecta"
  }' "$1"
