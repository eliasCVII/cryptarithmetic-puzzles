#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C VECES=1
cd "$(dirname "$0")"
out=${1:-resultados}
mkdir -p "$out"
out=$(realpath "$out")
case ${2:-completo} in
 ensayo) export KIB=16384 PASO=8; words=32768; reps=1; mode=ensayo;;
 completo) export KIB=976560 PASO=1; words=1048576; reps=5; mode=completo;;
 *) exit 2;;
esac
ulimit -c 0
(ulimit -v 976560)
signature() {
    echo "$mode $(hostname) $(gcc -dumpversion) $(ulimit -s)"
    sha256sum *_main.c utilidades.h *.sh *.awk *.gp controles.txt literatura.txt orden.txt simetrias.txt aleatorias.txt
}
if [[ -e $out/firma ]]; then
    signature | diff "$out/firma" - || { echo "Cambio el entorno o los archivos. Use otra salida."; exit 2; }
else
    signature > "$out/firma"
fi
exec > >(tee -a "$out/registro.log") 2>&1
stage() {
    local id=$1 limit=$2 dir
    shift 2
    dir=$out/$id
    if [[ -f $dir/.ok ]]; then echo "$id verificado anteriormente"; return; fi
    if [[ -e $dir ]]; then mv "$dir" "$(mktemp -d "$out/incompleto.XXXXXX")/"; fi
    date -u; echo "$id"
    timeout -k 10 "$limit" bash "$1" "$2" "$dir" "${@:3}" || return 1
    touch "$dir/.ok"
}
awk -f generar.awk | cmp - aleatorias.txt
: > "$out/casos.csv"
echo 'id,grupo,linea,entrada' > "$out/casos.csv"
awk -v f="$out/casos.csv" 'NF{print ++i "," FILENAME "," FNR "," $0 >> f;print}' controles.txt literatura.txt orden.txt simetrias.txt aleatorias.txt > "$out/lote.txt"
awk 'BEGIN{for(n=64;n<=16384;n*=16){a="A";while(length(a)<n)a=a a;print a "+" a "+" a "=" a}}' > "$out/largos.txt"
file=$out/lote.txt
if [[ $mode == ensayo ]]; then file=controles.txt; fi
stage control 180 experimentos.sh tiempos controles.txt 1
awk -F, 'NR>1 && $8!=substr("110101101",$4,1){exit 1} END{if(NR!=397)exit 1}' "$out/control/tiempos.csv"
stage nodos 900 experimentos.sh nodos "$file"
stage tiempos 3600 experimentos.sh tiempos "$file" "$reps"
awk -F, -v n="$(wc -l < "$file")" -v r="$reps" '
FNR==1{next}
NR==FNR{if(($2 in found)&&found[$2]!=$3)exit 1;found[$2]=$3;nodes++;next}
!($4 in found)||found[$4]!=$8{exit 1}
{times++} END{if(nodes!=11*n||times!=44*n*r)exit 1}' "$out/nodos/nodos.csv" "$out/tiempos/tiempos.csv"
VECES=20 stage largos 300 experimentos.sh localidad "$out/largos.txt" 3
echo "Controles, nodos, tiempos y largos completos"
errors=0
for v in 00 01 10 02 03 04 05 06 07 08 09; do
    s=64; if [[ $v == 00 ]]; then s=56; fi
    if [[ $v == 10 ]]; then s=48; fi
    q=$(((KIB*1024-s)/words))
    hi=$((q-9+1))
    if [[ $v == 00 ]]; then hi=$((q-5+1)); fi
    if [[ $v == 10 ]]; then hi=$(((q-1)/2+1)); fi
    lo=$((hi*98/100))
    if [[ $mode == ensayo ]]; then lo=1; fi
    stage "mem$v" 220 memoria.sh "$v" "$((words-1))" "$lo" "$hi" || { echo "REVISAR mem$v"; errors=1; }
done
if [[ $mode == completo ]] && command -v gprof && command -v valgrind && command -v cg_annotate; then
    stage perfiles 360 experimentos.sh perfiles literatura.txt || echo "Perfiles incompletos"
else
    echo "Perfiles omitidos"
fi
date -u
if ((errors)); then echo "Memoria pendiente de revision"; exit 1; fi
echo "Fin $mode. Revisar registro.log y respaldar la carpeta completa."
