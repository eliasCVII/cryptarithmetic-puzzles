/*****************************************************
 *
 * 00_main.c : Busqueda por aparicion sin indexar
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

unsigned int Digito(struct puzle *p, char letra) {
  unsigned int i;

  for (i = 0; i < p->cantidad_letras; i = i + 1) {
    if (p->letras_distintas[i] == letra) {
      return p->digitos_asignados[i];
    }
  }
  return 0;
}

int Verificar(struct puzle *p, unsigned int col, unsigned long suma) {
  unsigned int i, largo, resultado, esperado;
  unsigned char letra;

  if (col == p->largo_maximo) {
    return suma == 0;
  }
  resultado = p->cantidad_palabras - 1;
  for (i = 0; i < resultado; i = i + 1) {
    largo = strlen(p->palabras[i]);
    if (col < largo) {
      letra = p->palabras[i][largo - col - 1];
      suma = suma + Digito(p, letra);
    }
  }
  esperado = 0;
  largo = strlen(p->palabras[resultado]);
  if (col < largo) {
    letra = p->palabras[resultado][largo - col - 1];
    esperado = Digito(p, letra);
  }
  if (suma % BASE != esperado) {
    return 0;
  }
  return Verificar(p, col + 1, suma / BASE);
}

unsigned long Buscar(struct puzle *p, unsigned int nivel) {
  unsigned long soluciones;
  unsigned int d;
  unsigned int i;

  if (nivel == p->cantidad_letras) {
    for (i = 0; i < p->cantidad_palabras; i = i + 1) {
      if (p->palabras[i][1] != 0 && Digito(p, p->palabras[i][0]) == 0) {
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
  return Ejecutar(argc, argv, 0);
}
