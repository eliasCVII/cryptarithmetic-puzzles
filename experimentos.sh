#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
export LANG=C
fuentes=$(cd -- "$(dirname -- "$0")" && pwd)
modo=${1:-ayuda}
if [[ $modo == ayuda || $# -lt 2 ]]; then
    echo 'Uso: bash experimentos.sh {tiempos|localidad|perfiles|nodos|todo} SALIDA [ENTRADA [REPETICIONES]]'
    echo '     bash experimentos.sh generar SALIDA LARGO SUMANDOS'
    exit
fi
salida=$2
limite=1000000000
variantes=(00 00a 01 01a 01b 02 03 04 04a 05 06)
veces=${VECES:-1}
[[ $veces =~ ^[1-9][0-9]*$ ]] || exit 2
if [[ $modo == localidad ]]; then
    variantes=(05 06)
    modo=tiempos
fi
case $modo in
    generar)
        [[ $# == 4 ]] || exit 2
        largo=$3; sumandos=$4
        ;;
    tiempos|perfiles|nodos|todo)
        [[ $# -le 4 ]] || exit 2
        entrada=$(realpath -e -- "${3:-$fuentes/publicados.txt}")
        repeticiones=${4:-5}
        [[ $repeticiones =~ ^[1-9][0-9]*$ ]] || exit 2
        ;;
    *) echo "Modo desconocido: $modo" >&2; exit 2 ;;
esac
mkdir -- "$salida"
cd -- "$salida"
temporal=$(mktemp -d)
cleanup() {
    rm -rf -- "$temporal"
}
trap cleanup EXIT
{
    date -u; uname -a; gcc --version; echo "pila_KiB=$(ulimit -s)"
    awk -F: '/model name/ {print $2; exit}' /proc/cpuinfo
    echo "modo=$modo repeticiones=${repeticiones:-0} veces=$veces versiones=${variantes[*]}"
} > entorno.txt

compile() {
    local v=$1 destino=$2
    shift 2
    gcc "$@" "$fuentes/${v}_main.c" -o "$destino"
}

generate() {
    local n=$1 m=$2
    [[ $n =~ ^[1-9][0-9]{0,9}$ && $m =~ ^[1-9][0-9]{0,9}$ ]] &&
        (( n <= limite && m >= 2 && m <= limite )) || return 2
    awk -v n="$n" -v m="$m" '
        function palabra(c,    bloque,i,falta) {
            bloque=c
            for(i=1;i<8192;i*=2) bloque=bloque bloque
            for(falta=n;falta>=8192;falta-=8192) printf "%s",bloque
            printf "%s",substr(bloque,1,falta)
        }
        BEGIN {
            for (i=1;i<=m;i++) {
                if (i>1) printf "+"
                if (i==1) palabra("A")
                else if (i==2) palabra("B")
                else palabra("Z")
            }
            printf "="
            palabra("C")
            printf "\n"
        }'
}

if [[ $modo == generar ]]; then
    [[ $largo =~ ^[1-9][0-9]{0,9}$ && $sumandos =~ ^[1-9][0-9]{0,9}$ ]] &&
        (( largo + 1 <= limite / (sumandos + 1) )) || exit 2
    generate "$largo" "$sumandos" > entrada.txt
    exit
fi

cp -- "$entrada" entrada.txt
[[ -s entrada.txt ]] || { echo 'Se requiere al menos un puzzle.' >&2; exit 2; }
configuraciones=()
for v in "${variantes[@]}"; do
    for o in 0 1 2 3; do
        configuraciones+=("${v}_O$o")
        if [[ $modo == tiempos || $modo == todo ]]; then
            compile "$v" "$temporal/${v}_O$o" "-O$o"
        fi
    done
done

run_solver() (
    ulimit -v 976562 || exit 1
    exec "$@"
)

run_trials() {
    local rep i config v o
    echo 'rep,opt,version,linea,sumandos,largo,letras,encontrada,lectura_s,preparacion_s,busqueda_s,bytes_solicitados,asignacion' > tiempos.csv
    for config in "${configuraciones[@]}"; do
        run_solver "$temporal/$config" entrada.txt "$veces" > /dev/null
    done
    local cantidad=${#configuraciones[@]}
    for ((rep=1;rep<=repeticiones;rep++)); do
        for ((i=0;i<cantidad;i++)); do
            config=${configuraciones[((rep-1)*13+i)%cantidad]}
            v=${config%_*}; o=${config#*_O}
            run_solver "$temporal/$config" entrada.txt "$veces" > "$temporal/datos"
            awk -v r="$rep" -v o="$o" 'NR>1 {print r "," o "," $0}' \
                "$temporal/datos" >> tiempos.csv
        done
    done
}

if [[ $modo == tiempos || $modo == todo ]]; then
    run_trials
    esperadas=$(awk 'NF {n++} END {print n+0}' entrada.txt)
    awk -v esperadas="$esperadas" -v lista="${variantes[*]}" -v reps="$repeticiones" -f "$fuentes/resumen.awk" tiempos.csv > resumen.csv
    if command -v gnuplot > /dev/null; then
        gnuplot "$fuentes/graficos.gp"
    fi
fi
if [[ $modo == nodos || $modo == todo ]]; then
    echo 'version,linea,encontrada,nodos,hojas' > nodos.csv
    awk '/^  print_solution\(p, found\)/ {print "  printf(\"%u,%u,\", p->nodes, p->leaves);"} {print}' \
        "$fuentes/utilidades.h" > "$temporal/utilidades.h"
    for v in "${variantes[@]}"; do
        awk '
            /^struct puzzle {/ {print; print "  unsigned int nodes, leaves;"; next}
            /^int backtrack\(/ {recursivo=1}
            recursivo && /^$/ {print; margen="  "; contar=1; recursivo=0}
            /^    if \(entering\) {/ {print; margen="      "; contar=1}
            contar {
                print margen "p->nodes = p->nodes + 1;"
                print margen "if (level == p->num_unique) {"
                print margen "  p->leaves = p->leaves + 1;"
                print margen "}"
                contar=0
                next
            }
            {print}
        ' "$fuentes/${v}_main.c" > "$temporal/contar.c"
        gcc -O2 "$temporal/contar.c" -o "$temporal/contar"
        run_solver "$temporal/contar" entrada.txt > "$temporal/datos"
        awk -F, 'NR>1 {if (NF!=13 || ($5!=">10" && $11<1)) exit 1; print $1 "," $2 "," $6 "," $11 "," $12}' \
            "$temporal/datos" >> nodos.csv
    done
fi

if [[ $modo == perfiles || $modo == todo ]]; then
    for v in 04 04a 05 06; do
        gcc -pg "$fuentes/${v}_main.c" -o "$temporal/perfil$v"
        run_solver "$temporal/perfil$v" entrada.txt "$veces" > /dev/null
        gprof "$temporal/perfil$v" > "gprof_$v.txt"
        rm -- gmon.out
    done
    for v in 05 06; do
        gcc -g "$fuentes/${v}_main.c" -o "$temporal/cache$v"
        valgrind --tool=cachegrind --cachegrind-out-file="cache_$v.out" \
            "$temporal/cache$v" entrada.txt > /dev/null
        cg_annotate --auto=yes "cache_$v.out" > "cache_$v.txt"
        grep -E 'prepare_puzzle|verify_columns|backtrack|solve_puzzle|get_char_index' \
            "cache_$v.txt" > "funciones_$v.txt" || true
    done
fi
