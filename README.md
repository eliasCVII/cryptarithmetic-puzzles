# Criptoaritmética - Metodología de la Investigación II

E. Contreras V. y N. Díaz G. · Primavera 2026

**Compilar en Linux de 64 bits**

    gcc -O2 10_main.c -o solver

Para compilar otra versión, cambiar `10_main.c` por el archivo correspondiente. Mantener `utilidades.h` en la misma carpeta.

**Ejecutar**

    ./solver < corto.txt
    ./solver < puzzles.txt

Se requiere un archivo regular redirigido con < para leer cada línea dos veces. VECES=10 ./solver < corto.txt repite la búsqueda diez veces.

El archivo debe contener una suma por línea, sin espacios y con dos o más sumandos.

    A+A=B
    SEND+MORE=MONEY

Se admiten ceros iniciales. Cada letra conserva su dígito y letras distintas reciben dígitos distintos. Se imprime la primera solución de cada suma o `-1` si no existe.

**Medir tiempos y contar nodos**

    bash experimentos.sh tiempos tiempos_01 literatura.txt 7
    bash experimentos.sh nodos nodos_01 orden.txt

El primer comando realiza 7 repeticiones por versión y nivel de optimización. El segundo cuenta los nodos y las hojas por separado. Usar carpetas de salida nuevas.

**Campaña en Linux**

    bash cluster.sh resultados

Repetir el comando para retomar las etapas pendientes en el mismo nodo.

Las referencias adaptadas se ejecutan con letras mayúsculas, por ejemplo `MODE=first ./referencia < corto.txt`. Modos disponibles: first, all y count.
