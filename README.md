# Criptoaritmética - Metodología de la Investigación II

E. Contreras V. y N. Díaz G. · Primavera 2026

    gcc -O2 10_main.c -o solver
    ./solver entradas.txt

Cambiar 10_main.c por la versión a evaluar (00–10). Mantener utilidades.h en la misma carpeta.

Se asume un archivo de texto válido y memoria suficiente. Una suma por línea, sin espacios. Se admiten ceros iniciales y hasta diez letras distintas. El CSV registra la primera solución o -1, los tiempos de CPU y los bytes solicitados.

- entradas.txt contiene las 36.142 sumas compatibles de [Cryptator](https://github.com/arnaud-m/cryptator/tree/d407166e87e806008ed18f1eab1821f0cb492631/src/main/cryptarithms), en mayúsculas y sin espacios. Se conservan las repeticiones originales. Cada línea tiene dos o más sumandos, un solo resultado y únicamente letras A–Z y los signos + e =.
- literatura.txt contiene siete controles de la [tabla 1 de Campagna et al.](https://backoffice.biblio.ugent.be/download/1259252/1259299).
