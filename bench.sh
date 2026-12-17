#!/bin/sh
# Mide una o mas versiones sobre uno o mas archivos de puzles.
# Uso: ./bench.sh N "PUZZLES..." archivo.c [archivo2.c ...]
#   N:       cuantas veces se corre cada version sobre cada archivo
#   PUZZLES: uno o mas archivos de puzles entre comillas, por ejemplo "entradas.txt literatura.txt"
# Optimizacion: OPT=-O2 ./bench.sh ... (por defecto -O0)
# Nombre de la carpeta: NOMBRE=e1 ./bench.sh ... (por defecto bench)

set -e
cd "$(dirname "$0")"

if [ $# -lt 3 ]; then
  echo "Uso: $0 N \"PUZZLES...\" archivo.c [archivo2.c ...]"
  exit 1
fi
n=$1
puzzles=$2
shift 2
opt=${OPT:--O0}

nombre=${NOMBRE:-bench}

# Carpeta de resultados: fecha, maquina, nombre y optimizacion
dir=results/$(date +%Y-%m-%d_%H%M%S)_$(hostname)_${nombre}_${opt#-}
mkdir -p "$dir/bin" "$dir/salidas"

# Paso 0: anotar con que se midio
echo "fecha: $(date '+%d/%m/%Y %H:%M:%S')" > "$dir/info.txt"
echo "maquina: $(hostname) $(uname -sm)" >> "$dir/info.txt"
echo "compilador: $(gcc --version | head -n 1) $opt" >> "$dir/info.txt"
echo "n: $n  puzles: $puzzles" >> "$dir/info.txt"

# Paso 1: compilar cada version
for src in "$@"; do
  ver=$(basename "$src" .c)
  echo "compilando $ver"
  gcc $opt -o "$dir/bin/$ver" "$src"
done

# Paso 2: correr cada version N veces sobre cada archivo y guardar el csv que imprime
for src in "$@"; do
  ver=$(basename "$src" .c)
  for p in $puzzles; do
    nombre=$(basename "$p" .txt)
    echo "corriendo $ver con $p ($n veces)"
    i=1
    while [ $i -le $n ]; do
      "$dir/bin/$ver" "$p" > "$dir/salidas/${ver}_${nombre}_$i.csv"
      i=$((i + 1))
    done
  done
done

# Paso 3: juntar todo en un csv, agregando archivo y corrida al inicio de cada fila
encabezado=$(head -n 1 "$(ls "$dir"/salidas/*.csv | head -n 1)")
echo "archivo,corrida,$encabezado" > "$dir/datos.csv"
for f in "$dir"/salidas/*.csv; do
  nombre=$(basename "$f" .csv) # por ejemplo 10_main_entradas_1
  corrida=${nombre##*_}        # 1
  resto=${nombre%_*}           # 10_main_entradas
  archivo=${resto##*_}         # entradas
  tail -n +2 "$f" | sed "s/^/$archivo,$corrida,/" >> "$dir/datos.csv"
done

# Paso 4: resumen por version y archivo: puzles, encontradas, tiempo total de busqueda y nodos
# columnas de datos.csv: archivo,corrida,version,linea,sumandos,largo,letras,encontrada,lectura_s,preparacion_s,busqueda_s,nodos,...
echo "version,archivo,puzles,encontradas,busqueda_ms_promedio,nodos" > "$dir/resumen.csv"
awk -F , -v n="$n" 'NR > 1 {
    clave = $3 "," $1
    puzles[clave] = puzles[clave] + 1
    encontradas[clave] = encontradas[clave] + $8
    busqueda[clave] = busqueda[clave] + $11
    nodos[clave] = nodos[clave] + $12
  }
  END {
    for (clave in puzles)
      printf "%s,%d,%d,%.3f,%.0f\n", clave, puzles[clave] / n, encontradas[clave] / n, busqueda[clave] / n * 1000, nodos[clave] / n
  }' "$dir/datos.csv" | sort >> "$dir/resumen.csv"

echo "listo: $dir"
cat "$dir/resumen.csv"
