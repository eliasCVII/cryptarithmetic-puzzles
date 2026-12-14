set terminal pngcairo size 1280,760
set datafile separator ","
set xlabel "Número de línea del puzzle"
set ylabel "Mediana de tiempo de CPU (s)"
set key outside right
set grid ytics
set yrange [0:*]
set xtics autofreq
stats "resumen.csv" using 1 nooutput
primera = int(STATS_min)
stats "resumen.csv" using 3 nooutput
ultima = STATS_max

do for [o=0:3] {
    do for [c=8:10] {
        fase = word("preparacion busqueda total",c-7)
        set autoscale y
        set autoscale x
        stats "resumen.csv" every ::1 using (($2==o) ? column(c) : 1/0) nooutput
        set xrange [0.5:ultima+0.5]
        set yrange [0:(STATS_max>0 ? 1.1*STATS_max : 1e-6)]
        set output sprintf("%s_O%d.png",fase,o)
        set title sprintf("%s    GCC -O%d",fase,o)
        plot for [v=primera:6] "resumen.csv" every ::1 using 3:(($1==v && $2==o) ? column(c) : 1/0) with points pt (v+4) ps 1.5 title sprintf("Versión %02d",v)
        unset output
    }
}
