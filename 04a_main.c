/*****************************************************
 *
 * 04a_main.c : Verificacion iterativa con busqueda recursiva
 *
 * Programmers: E. Contreras V. y N. Diaz G.
 *
 ****************************************************/

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define BASE 10

struct puzle {
  char *texto;
  unsigned int *inicio;
  unsigned int *largos;
  unsigned int cantidad_palabras;
  unsigned int largo_maximo;
  unsigned char digitos_asignados[BASE];
  unsigned char digitos_usados[BASE];
  char letras_distintas[BASE];
  unsigned char cantidad_letras;
};

unsigned long MemoriaNecesaria(struct puzle *p, unsigned int largo) {
  unsigned long memoria, palabras;

  palabras = p->cantidad_palabras;

  memoria = sizeof(struct puzle) + largo + 1;
  return memoria + 2 * palabras * sizeof(unsigned int);
}

void Liberar(struct puzle *p) {
  free(p->inicio);
  free(p->largos);
  free(p);
}

unsigned char RegistrarLetra(struct puzle *p, char letra) {
  unsigned char i;

  for (i = 0; i < p->cantidad_letras; i = i + 1) {
    if (p->letras_distintas[i] == letra) {
      return i;
    }
  }
  if (i == BASE) {
    return BASE;
  }
  p->letras_distintas[i] = letra;
  p->cantidad_letras = i + 1;
  return i;
}

int SepararPalabras(struct puzle *p, char *texto) {
  unsigned int i, j;

  p->texto = texto;
  p->inicio = calloc(p->cantidad_palabras, sizeof(unsigned int));
  p->largos = calloc(p->cantidad_palabras, sizeof(unsigned int));
  if (p->inicio == NULL || p->largos == NULL) {
    return 0;
  }
  j = 0;
  for (i = 0; texto[i] != '\0'; i = i + 1) {
    if (texto[i] == '+' || texto[i] == '=') {
      p->largos[j] = i - p->inicio[j];
      j = j + 1;
      p->inicio[j] = i + 1;
    }
  }
  p->largos[j] = i - p->inicio[j];
  return 1;
}

int Preparar(struct puzle *p, char *texto) {
  unsigned int i, j, posicion;
  unsigned char indice;

  if (!SepararPalabras(p, texto)) {
    return -1;
  }
  for (j = 0; j < p->largo_maximo; j = j + 1) {
    for (i = 0; i < p->cantidad_palabras; i = i + 1) {
      if (j < p->largos[i]) {
        posicion = p->inicio[i] + p->largos[i] - j - 1;
        indice = RegistrarLetra(p, texto[posicion]);
        if (indice == BASE) {
          return 0;
        }
        texto[posicion] = indice;
      }
    }
  }
  return 1;
}

int Verificar(struct puzle *p, unsigned char nivel, unsigned int *columna, unsigned int *posicion, unsigned int *suma) {
  unsigned int i, resultado, largo;
  unsigned char letra;

  resultado = p->cantidad_palabras - 1;
  while (*columna < p->largo_maximo) {
    for (i = *posicion; i < resultado; i = i + 1) {
      largo = p->largos[i];
      if (*columna < largo) {
        letra = p->texto[p->inicio[i] + largo - *columna - 1];
        if (letra >= nivel) {
          *posicion = i;
          return BASE;
        }
        *suma = *suma + p->digitos_asignados[letra];
      }
    }
    largo = p->largos[resultado];
    if (*columna < largo) {
      letra = p->texto[p->inicio[resultado] + largo - *columna - 1];
      if (letra >= nivel) {
        *posicion = resultado;
        return *suma % BASE;
      }
      if (p->digitos_asignados[letra] != *suma % BASE) {
        return -1;
      }
    } else if (*suma % BASE != 0) {
      return -1;
    }
    *columna = *columna + 1;
    *posicion = 0;
    *suma = *suma / BASE;
  }
  if (*suma != 0) {
    return -1;
  }
  return BASE;
}

int Buscar(struct puzle *p, unsigned char nivel, unsigned int columna, unsigned int posicion, unsigned int suma) {
  unsigned char d, fin;
  int opcion;

  opcion = Verificar(p, nivel, &columna, &posicion, &suma);
  if (opcion < 0) {
    return 0;
  }
  if (nivel == p->cantidad_letras) {
    return 1;
  }
  d = 0;
  fin = BASE;
  if (opcion < BASE) {
    d = opcion;
    fin = d + 1;
  }
  while (d < fin) {
    if (!p->digitos_usados[d]) {
      p->digitos_asignados[nivel] = d;
      p->digitos_usados[d] = 1;
      if (Buscar(p, nivel + 1, columna, posicion, suma)) {
        return 1;
      }
      p->digitos_usados[d] = 0;
    }
    d = d + 1;
  }
  return 0;
}

int Resolver(struct puzle *p) {
  return Buscar(p, 0, 0, 0, 0);
}

#include "utilidades.h"

int main(int argc, char *argv[]) {
  return Ejecutar(argc, argv, "04a");
}
