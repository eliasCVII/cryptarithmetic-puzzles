# Criptoaritmética · 00 a 09

E. Contreras V. y N. Díaz G. — Metodología de la Investigación II

Este directorio contiene código y experimentos. Los diez programas se compilan por separado. Cada uno procesa un archivo regular, una igualdad por línea, sin espacios ni dígitos literales. Usar letras ASCII y al menos dos sumandos. Se distingue entre mayúsculas y minúsculas. Más de diez letras implica cero soluciones. Una letra siempre conserva su dígito y dos letras distintas no lo comparten.

## Compilar y ejecutar

    gcc -O2 06_main.c -o solver
    ./solver puzzles.txt
    ./solver corto.txt

Los dos archivos vienen incluidos. corto.txt contiene un solo puzle y puzzles.txt reúne varios ejemplos. Para compilar otra variante, cambia 06_main.c por el archivo correspondiente.

## Campañas

Usar una carpeta de salida nueva cada vez. Bash guarda entorno, compilador, entrada y resultados fuera de los fuentes. Los binarios son temporales. Cada comando se lanza desde el directorio de fuentes. Los modos disponibles incluyen tiempos, perfiles, localidad y generar.

    bash experimentos.sh tiempos resultados_cpu puzzles.txt 7
    bash experimentos.sh perfiles resultados_perfil puzzles.txt
    bash experimentos.sh todo resultados_completos puzzles.txt 7

El resumen de tiempos comprueba que coincida la cantidad de soluciones dentro de 00–01 y de 02–09. El programa muestra el número de soluciones por puzle.

Las corridas de tiempos ejecutan un calentamiento descartado por combinación y rotan el orden de inicio. Cada lote se ejecuta por separado con -O0, -O1, -O2 y -O3. El CSV identifica el puzle por número de línea dentro de entrada.txt. clock() mide CPU. lectura_s incluye dimensionar y releer una línea. preparacion_s incluye separación, orden, índices y, en 09, columnas. busqueda_s incluye verificar y contar todas las soluciones. total_s es la mediana de la suma por réplica, sin impresión ni liberación.

Para casos muy rápidos, separar el caso y repetir la búsqueda. Usar el mismo VECES para todas las versiones comparadas y conservar la entrada. Con VECES mayor que uno se mide reutilización de la preparación en caliente. total_s entonces estima una preparación y una búsqueda media. No mezclar con una ejecución única. Si los tiempos se redondean a cero, aumentar VECES antes de calcular razones.

    sed -n '5p' puzzles.txt > minimo.txt
    VECES=1000 bash experimentos.sh tiempos resultados_minimo minimo.txt 7

El modo perfiles compila 06–08 con -pg para gprof y 08–09 con -g para Cachegrind, sin opciones de optimización. Usar una entrada moderada. En Valgrind 3.26 la configuración predeterminada de Cachegrind registra instrucciones ejecutadas. Los informes de este modo se analizan como perfiles de instrucciones. El modo todo se detiene ante errores de dependencias.



## Diseño de entradas

- Líneas 1–5 de puzzles.txt controlan cero de una cifra, cero inicial, imposibilidad, resultado más corto y suma simple. A+B=BA tiene 0 soluciones en 00–01 y 9 en 02–09. A+B=AA no tiene ninguna. AB+C=D puede ser válida cuando A=0. A+B=C tiene 32 asignaciones.
- Líneas 6–14 mezclan longitudes, acarreos, clásicos y hasta veinte sumandos. Son ejemplos variados, no una serie en la que solo cambie un factor.
- Líneas 15–18 tienen dos sumandos de once posiciones y 4, 6, 8 y 10 letras. Cada una admite una única asignación. A+A=A fuerza A=0, F+F=A obliga F=5 y el acarreo da B=1. B+B=C y las columnas sucesivas fijan los restantes. Se repite B+B=C para completar el largo. Cambia la distribución de letras.
- 00 y 01 rechazan el cero inicial solo en palabras de más de una letra. Desde 02 se permite. El paso 01 a 02 también cambia el orden. No atribuir su diferencia de tiempo exclusivamente al orden ni calcular una aceleración global 00 a 09 como si fuera el mismo problema.

## Localidad y capacidad

    bash experimentos.sh generar entrada_larga 4096 8
    bash experimentos.sh localidad resultados_localidad entrada_larga/entrada.txt 7

Generar recibe largo y sumandos. Produce palabras repetidas A+B+Z+...=C. Con tres o más sumandos existe la asignación A=1, B=2, Z=0, C=3. Usar largos 64, 1024, 16384 y 262144 con ocho sumandos. Después fijar el largo y variar 4, 8, 16 y 64 sumandos. El modo localidad ejecuta solo 08 y 09. El costo de recorrer columnas y omitir posiciones ausentes puede cambiar junto con la localidad. Contrastar tiempos con el perfil de instrucciones.

## Memoria

El solver comprueba el tamaño de los arreglos dinámicos principales antes de reservarlos. El método para medir la frontera de 1 GB del proceso completo queda pendiente de acuerdo. En la guía se describen los tamaños calculados para cada representación.

## Energía

Medir cada versión compilada sobre el mismo archivo y con el equipo disponible para la prueba. Usar un lote suficientemente largo para que se distinga el consumo entre ejecuciones.

    gcc -O2 06_main.c -o solver
    bash energia.sh ./solver puzzles.txt

El script repite siete veces el mismo comando. Registrar los julios de `power/energy-pkg/` para cada repetición. La medición corresponde al paquete de CPU durante el lote completo. Para guardar la salida se puede ejecutar `bash energia.sh ./solver puzzles.txt > energia_06.txt 2>&1`. Sudo puede pedir contraseña en la terminal. El script no cambia los permisos del sistema.
