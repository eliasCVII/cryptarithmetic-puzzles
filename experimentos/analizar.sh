#!/bin/sh
# Arma las tablas y graficos de todos los experimentos a partir de las carpetas que dejan las partes.
# Uso: ./analizar.sh [CARPETA=results]
# Busca dentro de CARPETA la ultima carpeta de cada parte, por el final de su nombre:
#   *_e1_O0 (parte 1), *_e1_O2 (parte 2), *_e7 (parte 3), *_e4_O0 y *_e4_O2 (parte 4),
#   *_memoria (parte 5), *_lejano_O0 (parte 6), *_niveles_O0 a *_niveles_O3 (parte 7).
# Deja todo en results/analisis_<fecha>/ (csv con las tablas y png con los graficos).

set -e
cd "$(dirname "$0")/.."
r=${1:-results}
buscar() {
  ls -d "$r"/*_"$1" 2> /dev/null | tail -n 1
}
e1=$(buscar e1_O0)
e1o2=$(buscar e1_O2)
e4=$(buscar e4_O0)
e4o2=$(buscar e4_O2)
e5=$(buscar memoria)
e7=$(buscar e7)
lejano=$(buscar lejano_O0)
out=results/analisis_$(date +%Y-%m-%d_%H%M%S)
mkdir -p "$out"
{
  echo "e1 (-O0): $e1"
  echo "e1 (-O2): $e1o2"
  echo "e4 (-O0): $e4"
  echo "e4 (-O2): $e4o2"
  echo "e5: $e5"
  echo "e7: $e7"
  echo "lejano: $lejano"
  for o in O0 O1 O2 O3; do
    echo "niveles $o: $(buscar niveles_$o)"
  done
} | tee "$out/fuentes.txt"
if [ -z "$e1" ] || [ -z "$e1o2" ] || [ -z "$e4" ] || [ -z "$e5" ] || [ -z "$e7" ]; then
  echo "faltan carpetas obligatorias (e1, e1o2, e4, e5, e7)"
  exit 1
fi

# Grupo de W y de L de cada puzle, igual que en subconjunto.py
grupos='
function grupo_w(w) { return w <= 3 ? "2-3" : w <= 7 ? "4-7" : w <= 15 ? "8-15" : w <= 31 ? "16-31" : "32+" }
function grupo_l(l) { return l <= 6 ? "<=6" : l <= 8 ? "7-8" : ">=9" }'

# Paso 1: una fila por version y puzle, con la mediana del tiempo de busqueda entre repeticiones
# columnas de datos.csv: archivo,corrida,version,linea,sumandos,largo,letras,encontrada,
#                        lectura_s,preparacion_s,busqueda_s,nodos,...
por_puzle() {
  echo "version,linea,W,L,grupo_w,grupo_l,busqueda_ms,nodos"
  tail -n +2 "$1" | awk -F , '{ print $3 "," $4 "," $5 "," $6 "," $11 * 1000 "," $12 }' |
    sort -t , -k1,1 -k2,2n -k5,5g |
    awk -F , "$grupos"'
      function cerrar() {
        if (n > 0)
          print clave "," w "," l "," grupo_w(w) "," grupo_l(l) "," (t[int((n + 1) / 2)] + t[int((n + 2) / 2)]) / 2 "," nodos
      }
      $1 "," $2 != clave { cerrar(); clave = $1 "," $2; n = 0 }
      { n = n + 1; t[n] = $5; w = $3; l = $4; nodos = $6 }
      END { cerrar() }'
}
por_puzle "$e1/datos.csv" > "$out/e1_por_puzle.csv"
por_puzle "$e1o2/datos.csv" > "$out/e1_O2_por_puzle.csv"

# Paso 2 (E1): tabla por version: puzles, nodos totales, tiempo total y mediana por puzle
echo "version,puzles,nodos_total,busqueda_total_ms,mediana_por_puzle_ms" > "$out/e1_versiones.csv"
for v in $(tail -n +2 "$out/e1_por_puzle.csv" | cut -d , -f 1 | sort -u); do
  grep "^$v," "$out/e1_por_puzle.csv" | cut -d , -f 7,8 | sort -t , -k1,1g |
    awk -F , -v v="$v" '{ n = n + 1; t[n] = $1; s = s + $1; nodos = nodos + $2 }
      END { printf "%s,%d,%.0f,%.3f,%.3f\n", v, n, nodos, s, (t[int((n + 1) / 2)] + t[int((n + 2) / 2)]) / 2 }' >> "$out/e1_versiones.csv"
done

# Paso 3 (E2): mediana del tiempo y de los nodos por version y casilla (grupo de W x grupo de L)
echo "version,grupo_w,grupo_l,puzles,mediana_ms,mediana_nodos" > "$out/e2_casillas.csv"
tail -n +2 "$out/e1_por_puzle.csv" | sort -t , -k1,1 -k5,5 -k6,6 -k7,7g |
  awk -F , '
    function cerrar() {
      if (n > 0) {
        printf "%s,%d,%.6f,%.1f\n", clave, n, (t[int((n + 1) / 2)] + t[int((n + 2) / 2)]) / 2, (nd[int((n + 1) / 2)] + nd[int((n + 2) / 2)]) / 2
      }
    }
    $1 "," $5 "," $6 != clave { cerrar(); clave = $1 "," $5 "," $6; n = 0 }
    # los tiempos ya vienen ordenados por sort; los nodos se ordenan aparte (insercion)
    {
      n = n + 1
      t[n] = $7
      j = n
      while (j > 1 && nd[j - 1] > $8 + 0) {
        nd[j] = nd[j - 1]
        j = j - 1
      }
      nd[j] = $8 + 0
    }
    END { cerrar() }' >> "$out/e2_casillas.csv"
# Los tiempos y los nodos se ordenan independientemente.

# Paso 4 (E3): factorial orden x poda x compilacion con las versiones 02 a 05
echo "version,orden,poda,opt,nodos_total,busqueda_total_ms" > "$out/e3_factorial.csv"
for par in "02 palabra no" "03 columna no" "04 palabra si" "05 columna si"; do
  set -- $par
  awk -F , -v v="$1" -v o="$2" -v p="$3" '$1 == v { s = s + $7; nodos = nodos + $8 }
    END { printf "%s,%s,%s,O0,%.0f,%.3f\n", v, o, p, nodos, s }' "$out/e1_por_puzle.csv" >> "$out/e3_factorial.csv"
  awk -F , -v v="$1" -v o="$2" -v p="$3" '$1 == v { s = s + $7; nodos = nodos + $8 }
    END { printf "%s,%s,%s,O2,%.0f,%.3f\n", v, o, p, nodos, s }' "$out/e1_O2_por_puzle.csv" >> "$out/e3_factorial.csv"
done

# Paso 4b (compilador): tiempo total por version con -O0 y -O2, y mejora respecto de la version
# anterior con cada nivel (mejora = tiempo de la anterior / tiempo de esta)
total_por_version() {
  awk -F , 'NR > 1 { s[$1] = s[$1] + $7 } END { for (v in s) printf "%s,%.3f\n", v, s[v] }' "$1" | sort
}
total_por_version "$out/e1_por_puzle.csv" > "$out/tmp_O0.csv"
total_por_version "$out/e1_O2_por_puzle.csv" > "$out/tmp_O2.csv"
echo "version,busqueda_ms_O0,busqueda_ms_O2,O0_sobre_O2,mejora_O0,mejora_O2" > "$out/compilador.csv"
join -t , "$out/tmp_O0.csv" "$out/tmp_O2.csv" |
  awk -F , '{ m0 = ""; m2 = ""
    if (NR > 1) { m0 = sprintf("%.2f", a0 / $2); m2 = sprintf("%.2f", a2 / $3) }
    printf "%s,%s,%s,%.2f,%s,%s\n", $1, $2, $3, $2 / $3, m0, m2
    a0 = $2; a2 = $3 }' >> "$out/compilador.csv"
rm -f "$out"/tmp_O*.csv
# niveles -O0 a -O3 con 10 y 11 (si se corrio la parte 7)
echo "version,opt,busqueda_total_ms" > "$out/niveles.csv"
for o in O0 O1 O2 O3; do
  d=$(buscar niveles_$o)
  if [ -n "$d" ]; then
    por_puzle "$d/datos.csv" > "$out/niveles_$o.csv"
    total_por_version "$out/niveles_$o.csv" | sed "s/,/,$o,/" >> "$out/niveles.csv"
  fi
done

# Paso 5 (E4): ajustar costo por nodo = a * W + b por version (solo puntos de duplicacion)
# y comparar la recta con los puntos de control. ajustar DIR SUFIJO (SUFIJO vacio para -O0)
ajustar() {
  echo "version,a_us_por_sumando,b_us" > "$out/e4_ajuste$2.csv"
  echo "version,W,medido_us,predicho_us,error_pct" > "$out/e4_control$2.csv"
  for v in $(tail -n +2 "$1/duplicacion.csv" | cut -d , -f 1 | sort -u); do
    awk -F , -v v="$v" '$1 == v && $8 != "control" { print $2, $6 }' "$1/duplicacion.csv" > "$out/e4_$v$2.dat"
    gnuplot -e "set fit quiet; set fit logfile '/dev/null'; f(x) = a * x + b; a = 0.001; b = 0.05;
      fit f(x) '$out/e4_$v$2.dat' using 1:2 via a, b;
      set print '$out/e4_$v$2.fit'; print a, b" 2> /dev/null
    read a b < "$out/e4_$v$2.fit"
    echo "$v,$a,$b" >> "$out/e4_ajuste$2.csv"
    awk -F , -v v="$v" -v a="$a" -v b="$b" '$1 == v && $8 == "control" {
        p = a * $2 + b; printf "%s,%d,%s,%.4f,%.1f\n", v, $2, $6, p, (p - $6) * 100 / $6 }' \
      "$1/duplicacion.csv" >> "$out/e4_control$2.csv"
  done
}
ajustar "$e4" ""
if [ -n "$e4o2" ]; then
  ajustar "$e4o2" "_O2"
fi
# control lejano (parte 6): se compara con la recta de E4, no con la de su propia duplicacion
if [ -n "$lejano" ]; then
  awk -F , 'NR == FNR { if (FNR > 1) { a[$1] = $2; b[$1] = $3 }; next }
    FNR > 1 && $8 == "control" { p = a[$1] * $2 + b[$1]
      printf "%s,%d,%s,%.4f,%.1f\n", $1, $2, $6, p, (p - $6) * 100 / $6 }' \
    "$out/e4_ajuste.csv" "$lejano/duplicacion.csv" >> "$out/e4_control.csv"
fi

# Paso 6 (E5): memoria por sumando (pendiente de maxrss contra W) y W maximo en 1 GB
echo "version,bytes_por_sumando,W_max_1GB" > "$out/e5_memoria.csv"
for v in $(tail -n +2 "$e5/memoria.csv" | cut -d , -f 1 | sort -u); do
  awk -F , -v v="$v" '$1 == v && $7 == 0 { print $3, $6 * 1024 }' "$e5/memoria.csv" > "$out/e5_$v.dat"
  gnuplot -e "set fit quiet; set fit logfile '/dev/null'; g(x) = c * x + d; c = 10; d = 1000000;
    fit g(x) '$out/e5_$v.dat' using 1:2 via c, d;
    set print '$out/e5_$v.fit'; print c, d" 2> /dev/null
  read c d < "$out/e5_$v.fit"
  wmax=""
  if [ -f "$e5/resumen.txt" ]; then
    wmax=$(awk -v v="$v:" '$1 == v { print $NF }' "$e5/resumen.txt")
  fi
  echo "$v,$c,$wmax" >> "$out/e5_memoria.csv"
done
# el puzle final: cabe en 00 a 09, y resuelto de verdad con 10 y 11
cp "$e5/cabe_en_todas.csv" "$out/e5_cabe_en_todas.csv"
cp "$e5/final.csv" "$out/e5_final.csv"

# Paso 7 (E6): tiempo estimado para resolver un puzle dificil (el sintetico de E4, 3677979 nodos)
# del tamano del puzle final: el mas grande que cabe en 1 GB con 10.
echo "version,opt,W_max_1GB,us_por_nodo_estimado,nodos,segundos_estimados,horas_estimadas" > "$out/e6_estimacion.csv"
wmax=$(awk -F , '$1 == "10" { print $3 }' "$out/e5_memoria.csv")
for sufijo in "" "_O2"; do
  if [ -f "$out/e4_ajuste$sufijo.csv" ]; then
    if [ -z "$sufijo" ]; then opt=O0; dup=$e4; else opt=O2; dup=$e4o2; fi
    tail -n +2 "$out/e4_ajuste$sufijo.csv" | while IFS=, read v a b; do
      nodos=$(awk -F , -v v="$v" '$1 == v && $2 + 0 > max { max = $2 + 0; n = $5 } END { print n }' "$dup/duplicacion.csv")
      awk -v v="$v" -v o="$opt" -v w="$wmax" -v a="$a" -v b="$b" -v n="$nodos" 'BEGIN {
        c = a * w + b; printf "%s,%s,%.0f,%.4f,%.0f,%.1f,%.1f\n", v, o, w, c, n, c * n / 1000000, c * n / 1000000 / 3600 }' >> "$out/e6_estimacion.csv"
    done
  fi
done

# Paso 8 (E7): orden de los sumandos. Por puzle: nodos minimo, mediana, maximo y del orden original
# columnas de mapa.csv: linea,puzle,permutacion,original
# columnas de salida.csv: version,linea,sumandos,largo,letras,encontrada,...,nodos (10),...
awk -F , 'NR == FNR { if (FNR > 1) { puzle[$1] = $2; original[$1] = $4 }; next }
  FNR > 1 { print puzle[$2] "," $3 "," $10 "," original[$2] }' "$e7/mapa.csv" "$e7/salida.csv" |
  sort -t , -k1,1n -k3,3n > "$out/e7_ordenes.csv"
echo "puzle,W,ordenes,min,mediana,max,max_sobre_min,original" > "$out/e7_por_puzle.csv"
awk -F , '
  function cerrar() {
    if (n > 0)
      printf "%s,%s,%d,%.0f,%.1f,%.0f,%.17g,%.0f\n", p, w, n, x[1], (x[int((n + 1) / 2)] + x[int((n + 2) / 2)]) / 2, x[n], x[n] / x[1], orig
  }
  $1 != p { cerrar(); p = $1; n = 0 }
  { n = n + 1; x[n] = $3; w = $2; if ($4 == 1) orig = $3 }
  END { cerrar() }' "$out/e7_ordenes.csv" >> "$out/e7_por_puzle.csv"
echo "W,puzles,ordenes_por_puzle,mediana_max_sobre_min,mayor_max_sobre_min" > "$out/e7_por_W.csv"
tail -n +2 "$out/e7_por_puzle.csv" | sort -t , -k2,2n -k7,7g |
  awk -F , '
    function cerrar() { if (n > 0) printf "%s,%d,%s,%.6f,%.6f\n", w, n, ord, (r[int((n + 1) / 2)] + r[int((n + 2) / 2)]) / 2, r[n] }
    $2 != w { cerrar(); w = $2; n = 0 }
    { n = n + 1; r[n] = $7; ord = $3 }
    END { cerrar() }' >> "$out/e7_por_W.csv"
# ejemplo para la figura: el puzle con mas sumandos y mayor diferencia entre ordenes
ejemplo=$(tail -n +2 "$out/e7_por_puzle.csv" | sort -t , -k2,2n -k7,7g | tail -n 1 | cut -d , -f 1)
awk -F , -v p="$ejemplo" '$1 == p { n = n + 1; print n, $3, $4 }' "$out/e7_ordenes.csv" > "$out/e7_ejemplo.dat"

# Paso 9: graficos
cd "$out"
gnuplot <<'EOF'
set terminal pngcairo size 900,600 font ",11"
set datafile separator ","
set key outside right

# E1: nodos y tiempo total por version (escala logaritmica)
set output "e1_versiones.png"
set multiplot layout 1,2 title "E1: todas las versiones sobre el subconjunto (-O0)"
set logscale y
set style data histogram
set style fill solid 0.7
set xtics rotate by -45
set ylabel "nodos (total)"
plot "e1_versiones.csv" using 3:xtic(1) title "" lc rgb "#4477aa"
set ylabel "busqueda total (ms)"
plot "e1_versiones.csv" using 4:xtic(1) title "" lc rgb "#cc6677"
unset multiplot

# E3: grafico de efectos (orden en el eje x, una linea por poda y compilacion)
set output "e3_efectos.png"
set style data linespoints
set xtics norotate
set xrange [-0.3:1.3]
set multiplot layout 1,2 title "E3: orden de las letras x poda (x compilacion)"
set ylabel "nodos (total)"
set xtics ("por palabra" 0, "por columna" 1)
plot "< grep ',no,O0' e3_factorial.csv" using (strcol(2) eq "columna" ? 1 : 0):5 title "sin poda" lw 2, \
     "< grep ',si,O0' e3_factorial.csv" using (strcol(2) eq "columna" ? 1 : 0):5 title "con poda" lw 2
set ylabel "busqueda total (ms)"
plot "< grep ',no,O0' e3_factorial.csv" using (strcol(2) eq "columna" ? 1 : 0):6 title "sin poda -O0" lw 2, \
     "< grep ',si,O0' e3_factorial.csv" using (strcol(2) eq "columna" ? 1 : 0):6 title "con poda -O0" lw 2, \
     "< grep ',no,O2' e3_factorial.csv" using (strcol(2) eq "columna" ? 1 : 0):6 title "sin poda -O2" lw 2 dt 2, \
     "< grep ',si,O2' e3_factorial.csv" using (strcol(2) eq "columna" ? 1 : 0):6 title "con poda -O2" lw 2 dt 2
unset multiplot
EOF

# Compilador: tiempo total por version con -O0 y -O2 (escala logaritmica)
gnuplot <<'EOF'
set terminal pngcairo size 900,600 font ",11"
set datafile separator ","
set output "compilador.png"
set title "E1 con -O0 y con -O2: busqueda total por version"
set logscale y
set style data histogram
set style histogram clustered
set style fill solid 0.7
set key left top
set ylabel "busqueda total (ms)"
plot "compilador.csv" using 2:xtic(1) title "-O0" lc rgb "#4477aa", \
     "" using 3 title "-O2" lc rgb "#cc6677"
EOF

# E4: costo por nodo contra W, puntos medidos y recta ajustada (log-log). grafico_e4 SUFIJO
grafico_e4() {
  {
    echo 'set terminal pngcairo size 900,600 font ",11"'
    echo "set output \"e4_costo_por_nodo$1.png\""
    echo "set title \"E4: costo por nodo al duplicar W (L = 6) $1\""
    echo 'set logscale xy; set key left top'
    echo 'set xlabel "W (sumandos)"; set ylabel "microsegundos por nodo"'
    printf 'plot '
    sep=""
    tail -n +2 "e4_ajuste$1.csv" | while IFS=, read v a b; do
      printf '%s"e4_%s%s.dat" using 1:2 with points pt 7 title "%s", %s * x + %s with lines notitle' "$sep" "$v" "$1" "$v" "$a" "$b"
      sep=", "
    done
    echo
  } > e4.gp
  gnuplot e4.gp
}
grafico_e4 ""
if [ -f e4_ajuste_O2.csv ]; then
  grafico_e4 "_O2"
fi

# E5: memoria contra W, con la linea de 1 GB
{
  echo 'set terminal pngcairo size 900,600 font ",11"'
  echo 'set output "e5_memoria.png"'
  echo 'set title "E5: memoria maxima contra W (TOMATO+VIOLET=OLDLACE agrandado, sin busqueda)"'
  echo 'set key left top; set xlabel "W (sumandos)"; set ylabel "memoria maxima (MB)"'
  printf 'plot 1024 with lines dt 2 lc rgb "black" title "1 GB"'
  for f in e5_*.dat; do
    v=${f#e5_}
    v=${v%.dat}
    printf ', "%s" using 1:($2 / 1048576) with linespoints title "%s"' "$f" "$v"
  done
  echo
} > e5.gp
gnuplot e5.gp

# E7: nodos de cada orden del puzle de ejemplo, de menor a mayor
gnuplot <<EOF
set terminal pngcairo size 900,600 font ",11"
set output "e7_ejemplo.png"
set title "E7: nodos hasta la primera solucion segun el orden de los sumandos (puzle $ejemplo)"
set logscale y
set key left top
set xlabel "orden de los sumandos (de menos a mas nodos)"
set ylabel "nodos"
plot "e7_ejemplo.dat" using 1:2 with points pt 7 ps 0.6 title "cada orden", \
     "e7_ejemplo.dat" using (\$3 == 1 ? \$1 : 1/0):2 with points pt 9 ps 2.5 lc rgb "red" title "orden del archivo"
EOF

echo "listo: $out"
ls
