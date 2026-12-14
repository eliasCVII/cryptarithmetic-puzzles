BEGIN {
    FS=OFS=","
    if (lista=="") lista="00 00a 01 01a 01b 02 03 04 04a 05 06"
    cantidad=split(lista,versiones," ")
    for (j=1;j<=cantidad;j++) valida[versiones[j]]=1
}
NR==1 {
    if ($1!="rep" || $11!="busqueda_s") { fallo=1; exit 1 }
    print "version,opt,linea,sumandos,largo,encontrada,lectura_s,preparacion_s,busqueda_s,total_s,min_busqueda_s,max_busqueda_s,bytes_solicitados"
    next
}
function insert_value(k,campo,valor,    i) {
    i=cuenta[k]
    while (i>1 && datos[k,campo,i-1]>valor) {
        datos[k,campo,i]=datos[k,campo,i-1]; i--
    }
    datos[k,campo,i]=valor
}
function median(k,campo,    n) {
    n=cuenta[k]
    return (datos[k,campo,int((n+1)/2)]+datos[k,campo,int((n+2)/2)])/2
}
{
    v=$3; o=$2+0; linea=$4+0
    k=v SUBSEP o SUBSEP linea
    if ($1<1 || $1>reps || !(v in valida) || o<0 || o>3 || repetido[k,$1]++) {
        print "Configuracion o repeticion invalida en la fila " NR > "/dev/stderr"; fallo=1; next
    }
    cuenta[k]++
    if (linea>ultima) ultima=linea
    if (!(linea in existe)) distintas++
    existe[linea]=1
    if (NF!=13 || $8 !~ /^[01]$/ || ($8==0)!=($13=="-1")) {fallo=1; next}
    bytes[k]=$12
    orden=(v ~ /^(00a?|01b?)$/ ? 0 : 1) SUBSEP linea
    if ((orden in asignacion) && asignacion[orden]!=$13) {
        print "Cambio de primera solucion en la linea " linea > "/dev/stderr"; fallo=1
    }
    asignacion[orden]=$13
    grupo=linea
    if ((grupo in encontrada) && encontrada[grupo]!=$8) {
        print "Resultados incompatibles en el puzzle " linea > "/dev/stderr"; fallo=1
    }
    encontrada[grupo]=$8; sumandos[linea]=$5; largo[linea]=$6
    insert_value(k,"lectura",$9+0); insert_value(k,"preparacion",$10+0)
    if ($11==0 && $7!=">10") sin_resolucion++
    insert_value(k,"buscar",$11+0); insert_value(k,"total",$9+$10+$11)
}
END {
    if (sin_resolucion) print sin_resolucion " búsquedas sin resolución temporal. Aumentar VECES." > "/dev/stderr"
    if (distintas!=esperadas) {print "Faltan casos" > "/dev/stderr"; fallo=1}
    if (fallo || !ultima) exit 1
    for (j=1;j<=cantidad;j++) for (o=0;o<=3;o++) for (l=1;l<=ultima;l++) {
        if (!(l in existe)) continue
        v=versiones[j]
        k=v SUBSEP o SUBSEP l
        if (cuenta[k]!=reps) { print "Faltan mediciones" > "/dev/stderr"; exit 1 }
        printf "%s,%d,%d,%d,%d,%d,%.12f,%.12f,%.12f,%.12f,%.12f,%.12f,%d\n",v,o,l,sumandos[l],largo[l],encontrada[l],median(k,"lectura"),median(k,"preparacion"),median(k,"buscar"),median(k,"total"),datos[k,"buscar",1],datos[k,"buscar",reps],bytes[k]
    }
}
