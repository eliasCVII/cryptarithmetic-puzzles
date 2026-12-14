/*****************************************************
 *
 * 05_main.c : Busqueda y verificacion iterativas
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

struct pila {
  unsigned int columna[BASE + 1];
  unsigned int posicion[BASE + 1];
  unsigned int suma[BASE + 1];
  unsigned char siguiente[BASE + 1];
  unsigned char fin[BASE + 1];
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

unsigned char Cifra(struct puzle *p, unsigned int columna, unsigned int palabra) {
  if (columna >= p->largos[palabra]) {
    return BASE;
  }
  return p->texto[p->inicio[palabra] + p->largos[palabra] - columna - 1];
}

int Verificar(struct puzle *p, struct pila *pila, unsigned char nivel) {
  unsigned int columna, inicio, suma, i, resultado;
  unsigned char letra;

  columna = pila->columna[nivel];
  inicio = pila->posicion[nivel];
  suma = pila->suma[nivel];
  resultado = p->cantidad_palabras - 1;
  while (columna < p->largo_maximo) {
    for (i = inicio; i < resultado; i = i + 1) {
      letra = Cifra(p, columna, i);
      if (letra != BASE) {
        if (letra >= nivel) {
          pila->columna[nivel + 1] = columna;
          pila->posicion[nivel + 1] = i;
          pila->suma[nivel + 1] = suma;
          return BASE;
        }
        suma = suma + p->digitos_asignados[letra];
      }
    }
    letra = Cifra(p, columna, resultado);
    if (letra == BASE) {
      if (suma % BASE != 0) {
        return -1;
      }
    } else {
      if (letra >= nivel) {
        pila->columna[nivel + 1] = columna;
        pila->posicion[nivel + 1] = resultado;
        pila->suma[nivel + 1] = suma;
        return suma % BASE;
      }
      if (p->digitos_asignados[letra] != suma % BASE) {
        return -1;
      }
    }
    columna = columna + 1;
    suma = suma / BASE;
    inicio = 0;
  }
  if (suma != 0) {
    return -1;
  }
  return BASE;
}

int Resolver(struct puzle *p) {
  struct pila pila;
  unsigned char nivel, d;
  int entrar, opcion;

  nivel = 0;
  pila.columna[0] = 0;
  pila.posicion[0] = 0;
  pila.suma[0] = 0;
  entrar = 1;
  while (1) {
    if (entrar) {
      opcion = Verificar(p, &pila, nivel);
      pila.siguiente[nivel] = 0;
      pila.fin[nivel] = 0;
      if (opcion >= 0) {
        if (nivel == p->cantidad_letras) {
          return 1;
        }
        if (opcion < BASE) {
          pila.siguiente[nivel] = opcion;
          pila.fin[nivel] = opcion + 1;
        } else {
          pila.fin[nivel] = BASE;
        }
      }
    }
    d = pila.siguiente[nivel];
    while (d < pila.fin[nivel] && p->digitos_usados[d]) {
      d = d + 1;
    }
    if (d < pila.fin[nivel]) {
      pila.siguiente[nivel] = d + 1;
      p->digitos_asignados[nivel] = d;
      p->digitos_usados[d] = 1;
      nivel = nivel + 1;
      entrar = 1;
    } else {
      if (nivel == 0) {
        return 0;
      }
      nivel = nivel - 1;
      d = p->digitos_asignados[nivel];
      p->digitos_usados[d] = 0;
      entrar = 0;
    }
  }
}

#include "utilidades.h"

int main(int argc, char *argv[]) {
  return Ejecutar(argc, argv, "05");
}
