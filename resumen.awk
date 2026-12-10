BEGIN { FS=OFS="," }
NR==1 {
    if ($1!="rep" || $11!="busqueda_s") { fallo=1; exit 1 }
    print "version,opt,linea,sumandos,largo,soluciones,lectura_s,preparacion_s,busqueda_s,total_s,min_busqueda_s,max_busqueda_s"
    next
}
function agregar(k,campo,valor,    i) {
    i=cuenta[k]
    while (i>1 && datos[k,campo,i-1]>valor) {
        datos[k,campo,i]=datos[k,campo,i-1]; i--
    }
    datos[k,campo,i]=valor
}
function mediana(k,campo,    n) {
    n=cuenta[k]
    return (datos[k,campo,int((n+1)/2)]+datos[k,campo,int((n+2)/2)])/2
}
{
    v=$3+0; o=$2+0; linea=$4+0
    k=v SUBSEP o SUBSEP linea
    if ($1<1 || $1>reps || v<primera || v>9 || o<0 || o>3 || repetido[k,$1]++) {
        print "Configuracion o repeticion invalida en la fila " NR > "/dev/stderr"; fallo=1; next
    }
    cuenta[k]++
    if (linea>ultima) ultima=linea
    existe[linea]=1
    grupo=(v<2 ? 0 : 1) SUBSEP linea
    if ((grupo in soluciones) && soluciones[grupo]!=$8) {
        print "Conteos distintos en el puzzle " linea > "/dev/stderr"; fallo=1
    }
    soluciones[grupo]=$8; sumandos[linea]=$5; largo[linea]=$6
    agregar(k,"lectura",$9+0); agregar(k,"preparacion",$10+0)
    if ($11==0) sin_resolucion++
    agregar(k,"buscar",$11+0); agregar(k,"total",$9+$10+$11)
}
END {
    if (sin_resolucion) print sin_resolucion " búsquedas sin resolución temporal. Aumentar VECES." > "/dev/stderr"
    if (fallo || !ultima) exit 1
    for (v=primera;v<=9;v++) for (o=0;o<=3;o++) for (l=1;l<=ultima;l++) {
        if (!(l in existe)) continue
        k=v SUBSEP o SUBSEP l
        if (cuenta[k]!=reps) { print "Faltan mediciones" > "/dev/stderr"; exit 1 }
        printf "%02d,%d,%d,%d,%d,%d,%.12f,%.12f,%.12f,%.12f,%.12f,%.12f\n",v,o,l,sumandos[l],largo[l],soluciones[(v<2 ? 0 : 1) SUBSEP l],mediana(k,"lectura"),mediana(k,"preparacion"),mediana(k,"buscar"),mediana(k,"total"),datos[k,"buscar",1],datos[k,"buscar",reps]
    }
}
