/*****************************************************
 *
 * 01_main.c : Indices de letras y largos guardados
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

int Verificar(struct puzle *p, unsigned int col, unsigned long suma) {
  unsigned int i, largo, resultado, esperado;
  unsigned char letra;

  if (col == p->largo_maximo) {
    return suma == 0;
  }
  resultado = p->cantidad_palabras - 1;
  for (i = 0; i < resultado; i = i + 1) {
    largo = p->largos[i];
    if (col < largo) {
      letra = p->palabras[i][largo - col - 1];
      suma = suma + p->digitos_asignados[letra];
    }
  }
  esperado = 0;
  largo = p->largos[resultado];
  if (col < largo) {
    letra = p->palabras[resultado][largo - col - 1];
    esperado = p->digitos_asignados[letra];
  }
  if (suma % BASE != esperado) {
    return 0;
  }
  return Verificar(p, col + 1, suma / BASE);
}

unsigned long Buscar(struct puzle *p, unsigned int nivel) {
  unsigned long soluciones;
  unsigned int d;
  unsigned int i, inicial;

  if (nivel == p->cantidad_letras) {
    for (i = 0; i < p->cantidad_palabras; i = i + 1) {
      inicial = p->palabras[i][0];
      if (p->largos[i] > 1 && p->digitos_asignados[inicial] == 0) {
        return 0;
      }
    }
    if (!Verificar(p, 0, 0)) {
      return 0;
    }
    if (p->imprimir) {
      Mostrar(p);
    }
    return 1;
  }
  soluciones = 0;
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
  return Ejecutar(argc, argv, 1);
}
