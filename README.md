# Criptoaritmética · Primera solución

E. Contreras V. y N. Díaz G. · Metodología de la Investigación II

## Uso

En Linux de 64 bits, desde el directorio de los fuentes.

    gcc -O2 00_main.c -o solver
    ./solver corto.txt
    ./solver puzzles.txt

Cada línea contiene una igualdad sin espacios, con letras ASCII, dos o más sumandos y un resultado. Se distinguen mayúsculas y minúsculas. Se permiten ceros iniciales, incluso en el resultado. Cada letra conserva su dígito y letras distintas reciben dígitos distintos. Se supone sintaxis correcta. Archivo regular con saltos LF o CRLF. Se acepta la última línea sin salto.

Se prueba cada dígito disponible desde 0 hasta 9. La búsqueda termina en la primera asignación válida o al agotar el árbol. El CSV identifica la línea del archivo. encontrada vale 1 o 0. La última columna muestra las parejas letra=dígito o -1. No se cuenta el total de soluciones. Se pueden obtener asignaciones distintas si cambia el orden de las letras. Una entrada con más de diez letras se descarta antes de buscar.

## Evolución

| Archivo | Decisión y comparación |
|---|---|
| 00_main.c | Punteros a palabras en un texto común, letras por aparición, búsqueda secuencial de dígitos y strlen durante la verificación completa. |
| 00a_main.c | Guarda el inicio y largo de cada palabra. Conserva las letras y la búsqueda secuencial del dígito de 00. |
| 01_main.c | Agrega índices de letras a 00a para consultar directamente los dígitos. Mantiene el orden por palabra. |
| 01a_main.c | Parte de 01. Ordena las letras por columnas desde las unidades y verifica al completar la asignación. |
| 01b_main.c | Parte de 01. Mantiene el orden por palabra y descarta la rama si una columna ya contradice la suma. |
| 02_main.c | Registra desde unidades, sumandos antes del resultado. Comprueba las columnas en cuanto se conocen sus dígitos. Cambian el orden y la poda juntos. |
| 03_main.c | Si solo falta el resultado de una columna, prueba únicamente el residuo de la suma. |
| 04_main.c | Pasa por valor la columna, el término pendiente y la suma parcial a cada hijo. verify_columns modifica las copias locales de backtrack. |
| 04a_main.c | Recorre las columnas con un ciclo en verify_columns. backtrack sigue siendo recursiva. |
| 05_main.c | Sustituye ambas recursiones por ciclos y guarda el camino activo en una pila de once posiciones, incluida la raíz. |
| 06_main.c | Conserva el control de 05. Usa una matriz plana con una fila por columna decimal, desde unidades. BASE marca las posiciones vacías. |

Para separar los efectos, comparar 01 con 01a y 01b con 02 para estudiar el orden. Comparar 01 con 01b y 01a con 02 para estudiar la poda. Entre 01a y 01b cambian dos cosas a la vez. En 04 → 04a se elimina la recursión de verify_columns y en 04a → 05 la de backtrack. Las etiquetas de versión se leen como texto.

Cada fuente declara su estructura. utilidades.h se incluye antes de main y después de las funciones específicas que invoca. Así se respeta el orden de definición sin prototipos. prepare_puzzle devuelve 1 si el caso está listo, 0 si excede diez letras y -1 ante fallo de reserva. En las variantes con poda, verify_columns devuelve -1 al rechazar, BASE si no fuerza dígito o un dígito de 0 a 9. Se distingue una hoja válida mediante el nivel.

## Entradas

- orden.txt reúne permutaciones de los mismos sumandos en las líneas 1–3, 4–5, 6–7, 8–9 y 10–15. Comparar los nodos dentro de cada grupo para una misma versión. Cambiar el orden de entrada puede cambiar la primera solución.
- corto.txt contiene A+A=B. La primera asignación es A=1 B=2.
- controles.txt comprueba ceros, acarreos, resultados cortos, once letras y veinte sumandos. Encontrada por línea debe ser 1 1 0 1 0 1 1 0 1.
- publicados.txt contiene siete sumas de dos sumandos. I+BB=ILL aparece en el estudio de Jason Jeremy Iman sobre fuerza bruta y backtracking. Las otras seis se encuentran en la [tabla 1 de experimentos con Datalog y XSB](https://backoffice.biblio.ugent.be/download/1259252/1259299#page=11).
- multiples.txt agrupa un caso de esa misma tabla, el ejemplo de [OR-Tools](https://developers.google.com/optimization/cp/cryptarithmetic) y tres controles adicionales. Se aplican nuestras reglas en todos los casos.
- puzzles.txt conserva la mezcla de ejemplos locales. No constituye una serie ordenada por dificultad.

La referencia principal es [GeeksforGeeks](https://www.geeksforgeeks.org/dsa/solving-cryptarithmetic-puzzles/). Para más de dos sumandos se generaliza la suma de cada columna. Las instancias publicadas se reutilizan como entradas. Los tiempos y conteos publicados bajo otras reglas no son resultados de esta implementación.

## Campañas

Usar una carpeta nueva para cada comando. El número final indica réplicas externas. VECES repite la búsqueda sobre la misma preparación y reinicia la asignación cada vez.

    bash experimentos.sh tiempos prueba publicados.txt 7
    bash experimentos.sh tiempos varios multiples.txt 7
    bash experimentos.sh nodos permutaciones orden.txt
    bash experimentos.sh nodos arbol publicados.txt
    bash experimentos.sh perfiles perfiles publicados.txt
    bash experimentos.sh generar ejemplo 1024 8
    bash experimentos.sh localidad columnas ejemplo/entrada.txt 7
    VECES=1000 bash experimentos.sh tiempos breves corto.txt 7

El modo tiempos ejecuta once programas con -O0, -O1, -O2 y -O3, descarta un calentamiento y rota el orden. localidad usa solo 05 y 06. Los datos, el entorno y la entrada se guardan por campaña. La lectura incluye dimensionamiento, estructura, reserva del texto y relectura. La preparación incluye la representación y el registro. En 06 incluye liberar el texto tras construir la matriz. La búsqueda mide CPU con clock(), incluido el reinicio de los dígitos. Impresión y liberación final quedan fuera. total_s es la mediana de la suma de los tres intervalos por réplica. Con VECES mayor que uno se usa la búsqueda media en caliente. Si hay ceros por resolución temporal, separar esos casos y repetir con más VECES. No calcular cocientes con tiempos cero.

resumen.awk revisa la existencia de solución, la asignación por grupo de orden (00, 00a, 01 y 01b por palabra, las demás por columna) y las réplicas. Los gráficos se generan con Gnuplot si está instalado. Para regenerarlos desde la carpeta de fuentes se puede usar (cd prueba && gnuplot ../graficos.gp). El eje X identifica la línea del archivo.

nodos genera copias temporales instrumentadas con AWK. Cuenta las entradas a un estado, incluida la raíz, y las asignaciones completas alcanzadas antes de verificar. Es una ejecución independiente sin tiempos comparables. Si cambia el formato del código, revisar las reglas de instrumentación. perfiles usa gprof en 04, 04a, 05 y 06 y Cachegrind en 05–06. Revisar eventos registrados antes de interpretar la caché. todo ejecuta tiempos, nodos y perfiles.

## Presupuesto de memoria

bytes_solicitados suma los tamaños pedidos a calloc para la estructura, el texto y su representación en el pico de preparación. Sea b el largo de línea sin salto, p el número de palabras incluido el resultado y L el largo máximo. Con punteros de ocho bytes y unsigned int de cuatro se solicitan, además de sizeof(struct puzle), b+1+8p bytes en 00–05 y b+1+pL en 06. La última libera el texto antes de buscar. En 05–06 la pila explícita es local. En las versiones anteriores a 04a, la verificación recursiva puede agotar la pila al aumentar L. En 04a la recursión de búsqueda alcanza como máximo once niveles.

Al ejecutar el binario directamente solo se comprueban las reservas propias. Los scripts de tiempos y frontera añaden ulimit -v 976562 en Bash para limitar el espacio virtual de cada proceso a 999.999.488 bytes antes de redondear a páginas. No es una cuota agregada del trabajo del clúster. Los perfiles de Valgrind se realizan aparte. Confirmar las herramientas y la política del clúster antes de la campaña.

    bash memoria.sh 05 limite05 3 240000000 250000000
    bash memoria.sh 06 limite06 3 120000000 130000000

Estos comandos producen archivos grandes y requieren GNU time. Son intervalos tentativos, no resultados. Cada ensayo usa -O2 y un proceso nuevo. Para tres sumandos y cuatro palabras de largo L formadas solo por A, la única solución es A=0. Se comprueba la asignación. Los tamaños dinámicos son 4L+36 más la estructura en 05 y 8L+4 más la estructura en 06. Se exige un extremo inferior válido y otro superior rechazado. El script hace bisección y registra el pico residente en KiB de cada éxito. Comprobar de nuevo ambos extremos en la máquina definitiva. Esta prueba mide capacidad de almacenamiento en una familia concreta. No determina la dificultad máxima del árbol.
