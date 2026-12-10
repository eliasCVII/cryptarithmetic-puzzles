/*****************************************************
 *
 * 08_main.c : Busqueda y verificacion iterativas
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

int Verificar(struct puzle *p, unsigned int nivel) {
  unsigned int i, col, inicio, fin;
  unsigned long suma;
  unsigned char letra;
  unsigned int largo, resultado;

  col = p->columna[nivel];
  inicio = p->posicion[nivel];
  suma = p->suma[nivel];
  resultado = p->cantidad_palabras - 1;
  while (col < p->largo_maximo) {
    fin = resultado;
    for (i = inicio; i < fin; i = i + 1) {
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
        p->posicion[nivel + 1] = fin;
        return suma % BASE;
      }
      if (p->digitos_asignados[letra] != suma % BASE) {
        return -1;
      }
    }
    col = col + 1;
    suma = suma / BASE;
    inicio = 0;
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

#define PREPARAR_CASO(caso) 1
#include "utilidades.h"

int main(int argc, char *argv[]) {
  return Ejecutar(argc, argv, 8);
}
