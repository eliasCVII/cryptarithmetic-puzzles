#!/bin/bash
set -eu
export LC_ALL=C
if [ "$#" -ne 5 ]; then
    echo "Uso: bash memoria.sh VERSION DIRECTORIO SUMANDOS INFERIOR SUPERIOR" >&2
    exit 1
fi
cap=${KIB:-976560}
[[ $cap =~ ^[1-9][0-9]{3,5}$ && ${PASO:-1} =~ ^[1-9][0-9]{0,7}$ ]] || exit 1
(( cap <= 976560 )) || exit 1
version=$1
salida=$2
m=$3
menor=$4
mayor=$5
[[ $version =~ ^(0[0-9]|10)$ ]] || exit 1
for valor in "$m" "$menor" "$mayor"; do
    [[ $valor =~ ^[1-9][0-9]{0,8}$ ]] || exit 1
done
(( m >= 2 && menor < mayor )) || exit 1
mkdir "$salida"
gcc -O2 "$(dirname "$0")/${version}_main.c" -o "$salida/solver"
cd "$salida"
trap 'rm -f solver caso.txt' EXIT
{ date -u; uname -a; gcc --version; echo "pila_KiB=$(ulimit -s)"; } > entorno.txt
echo 'version,sumandos,largo,estado,rss_kib' > frontera.csv
record_case() {
    echo "$version,$m,$1,$2,$3" | tee -a frontera.csv
}
test_case() {
    local largo=$1
    if (( (m+1)*(largo+1) > 1000000000 )); then
        record_case "$largo" excede_texto ""
        return 1
    fi
    awk -v n="$largo" -v m="$m" '
    BEGIN {
        bloque="A"
        for(i=1;i<8192;i*=2) bloque=bloque bloque
        for(i=0;i<=m;i++) {
            if(i==m) printf "="
            else if(i>0) printf "+"
            for(j=n;j>=8192;j-=8192) printf "%s",bloque
            printf "%s",substr(bloque,1,j)
        }
        print ""
    }' > caso.txt || exit 2
    if (export VECES=1 && ulimit -v "$cap" && exec /usr/bin/time -f %M -o rss.txt ./solver < caso.txt) > datos.csv 2> error.txt; then
        awk -F, 'NR==2 && $6==1 && $11=="A=0" {ok=1} END {exit !(ok && NR==2)}' datos.csv || exit 2
        record_case "$largo" resuelto "$(cat rss.txt)"
        return 0
    fi
    if grep -Eq 'Cannot allocate memory|excede.*(presupuesto|memoria)' error.txt; then
        record_case "$largo" memoria ""
        return 1
    fi
    cat error.txt >&2
    exit 2
}
test_case "$menor" || { echo "El limite inferior debe caber." >&2; exit 1; }
if test_case "$mayor"; then
    echo "Tambien cabe el limite superior. Amplia el intervalo." >&2
    exit 1
fi
while (( mayor - menor > ${PASO:-1} )); do
    medio=$(((menor+mayor)/2))
    if test_case "$medio"; then
        menor=$medio
    else
        mayor=$medio
    fi
done
echo "Mayor largo observado $menor. Menor rechazo observado $mayor." | tee frontera.txt
