/*****************************************************
 *
 * 09_main.c : Recorrido de columnas contiguas
 *
 * Programmers: E. Contreras V. y N. Diaz G.
 *
 * Santiago de Chile, 9/12/2026
 *
 ****************************************************/

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "estructuras.h"

int PrepararColumnas(struct puzle *caso) {
  unsigned int columna, palabra, largo, resultado, posicion;
  unsigned long letras, disponible, columnas;

  resultado = caso->cantidad_palabras - 1;
  letras = 0;
  for (palabra = 0; palabra < resultado; palabra = palabra + 1) {
    letras = letras + caso->largos[palabra];
  }
  columnas = caso->largo_maximo;
  disponible = PRESUPUESTO_BYTES - caso->bytes_base;
  if (letras + columnas > disponible ||
      columnas + 1 > (disponible - letras - columnas) / sizeof(unsigned int)) {
    fprintf(stderr, "Las columnas exceden el presupuesto de memoria.\n");
    return 0;
  }
  caso->inicio_columna = calloc(columnas + 1, sizeof(unsigned int));
  caso->sumandos_por_columna = calloc(letras, sizeof(unsigned char));
  caso->resultado_por_columna = calloc(columnas, sizeof(unsigned char));
  if (!caso->inicio_columna || !caso->sumandos_por_columna || !caso->resultado_por_columna) {
    perror("Reserva de columnas");
    return 0;
  }
  posicion = 0;
  for (columna = 0; columna < columnas; columna = columna + 1) {
    caso->inicio_columna[columna] = posicion;
    for (palabra = 0; palabra < resultado; palabra = palabra + 1) {
      largo = caso->largos[palabra];
      if (columna < largo) {
        caso->sumandos_por_columna[posicion] = caso->palabras[palabra][largo - 1 - columna];
        posicion = posicion + 1;
      }
    }
    largo = caso->largos[resultado];
    caso->resultado_por_columna[columna] = BASE;
    if (columna < largo) {
      caso->resultado_por_columna[columna] = caso->palabras[resultado][largo - 1 - columna];
    }
  }
  caso->inicio_columna[columnas] = posicion;
  return 1;
}

int Verificar(struct puzle *p, unsigned int nivel) {
  unsigned int i, col, inicio, fin;
  unsigned long suma;
  unsigned char letra;

  col = p->columna[nivel];
  inicio = p->posicion[nivel];
  suma = p->suma[nivel];
  while (col < p->largo_maximo) {
    fin = p->inicio_columna[col + 1];
    for (i = inicio; i < fin; i = i + 1) {
      letra = p->sumandos_por_columna[i];
      if (letra >= nivel) {
        p->columna[nivel + 1] = col;
        p->suma[nivel + 1] = suma;
        p->posicion[nivel + 1] = i;
        return BASE;
      }
      suma = suma + p->digitos_asignados[letra];
    }
    letra = p->resultado_por_columna[col];
    if (letra == BASE) {
      if (suma % BASE != 0) {
        return -1;
      }
    } else {
      if (letra >= nivel) {
        p->columna[nivel + 1] = col;
        p->suma[nivel + 1] = suma;
        p->posicion[nivel + 1] = fin;
        return suma % BASE;
      }
      if (p->digitos_asignados[letra] != suma % BASE) {
        return -1;
      }
    }
    col = col + 1;
    suma = suma / BASE;
    inicio = fin;
  }
  if (suma != 0) {
    return -1;
  }
  return BASE;
}

unsigned long Buscar(struct puzle *p, unsigned int nivel) {
  unsigned int siguiente[BASE + 1], fin[BASE + 1], d;
  unsigned long soluciones;
  int entrar, opcion;

  soluciones = 0;
  entrar = 1;
  while (1) {
    if (entrar) {
      opcion = Verificar(p, nivel);
      siguiente[nivel] = 0;
      fin[nivel] = 0;
      if (opcion >= 0) {
        if (nivel == p->cantidad_letras) {
          soluciones = soluciones + 1;
          if (p->imprimir) {
            Mostrar(p);
          }
        } else if (opcion < BASE) {
          siguiente[nivel] = opcion;
          fin[nivel] = opcion + 1;
        } else {
          fin[nivel] = BASE;
        }
      }
    }
    d = siguiente[nivel];
    while (d < fin[nivel] && p->digitos_usados[d]) {
      d = d + 1;
    }
    if (d < fin[nivel]) {
      siguiente[nivel] = d + 1;
      p->digitos_asignados[nivel] = d;
      p->digitos_usados[d] = 1;
      nivel = nivel + 1;
      entrar = 1;
    } else {
      if (nivel == 0) {
        break;
      }
      nivel = nivel - 1;
      d = p->digitos_asignados[nivel];
      p->digitos_usados[d] = 0;
      entrar = 0;
    }
  }
  return soluciones;
}

#define PREPARAR_CASO(caso) PrepararColumnas(caso)
#include "utilidades.h"

int main(int argc, char *argv[]) {
  return Ejecutar(argc, argv, 9);
}
