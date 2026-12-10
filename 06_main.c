/*****************************************************
 *
 * 06_main.c : Reuso de suma parcial y sumando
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

int Verificar(struct puzle *p, unsigned int nivel, unsigned int col,
              unsigned int inicio, unsigned long suma) {
  unsigned int i, largo, resultado;
  unsigned char letra;

  if (col == p->largo_maximo) {
    if (suma != 0) {
      return -1;
    }
    return BASE;
  }
  resultado = p->cantidad_palabras - 1;
  for (i = inicio; i < resultado; i = i + 1) {
    largo = p->largos[i];
    if (col < largo) {
      letra = p->palabras[i][largo - col - 1];
      if (letra >= nivel) {
        p->columna[nivel + 1] = col;
        p->suma[nivel + 1] = suma;
        p->posicion[nivel + 1] = i;
        return BASE;
      }
      suma = suma + p->digitos_asignados[letra];
    }
  }
  largo = p->largos[resultado];
  letra = BASE;
  if (col < largo) {
    letra = p->palabras[resultado][largo - col - 1];
  }
  if (letra == BASE) {
    if (suma % BASE != 0) {
      return -1;
    }
  } else {
    if (letra >= nivel) {
      p->columna[nivel + 1] = col;
      p->suma[nivel + 1] = suma;
      p->posicion[nivel + 1] = resultado;
      return suma % BASE;
    }
    if (p->digitos_asignados[letra] != suma % BASE) {
      return -1;
    }
  }
  return Verificar(p, nivel, col + 1, 0, suma / BASE);
}

unsigned long Buscar(struct puzle *p, unsigned int nivel) {
  unsigned long soluciones;
  unsigned int d;
  int opcion;

  opcion = Verificar(p, nivel, p->columna[nivel], p->posicion[nivel], p->suma[nivel]);
  if (opcion < 0) {
    return 0;
  }
  if (nivel == p->cantidad_letras) {
    if (p->imprimir) {
      Mostrar(p);
    }
    return 1;
  }
  soluciones = 0;
  if (opcion < BASE) {
    d = opcion;
    if (!p->digitos_usados[d]) {
      p->digitos_asignados[nivel] = d;
      p->digitos_usados[d] = 1;
      soluciones = Buscar(p, nivel + 1);
      p->digitos_usados[d] = 0;
    }
    return soluciones;
  }
  for (d = 0; d < BASE; d = d + 1) {
    if (!p->digitos_usados[d]) {
      p->digitos_asignados[nivel] = d;
      p->digitos_usados[d] = 1;
      soluciones = soluciones + Buscar(p, nivel + 1);
      p->digitos_usados[d] = 0;
    }
  }
  return soluciones;
}

#define PREPARAR_CASO(caso) 1
#include "utilidades.h"

int main(int argc, char *argv[]) {
  return Ejecutar(argc, argv, 6);
}
