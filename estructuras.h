/*****************************************************
 *
 * estructuras.h : Datos del puzle y estado por nivel
 *
 * Programmers: E. Contreras V. y N. Diaz G.
 *
 * Santiago de Chile, 9/12/2026
 *
 ****************************************************/

#define BASE 10
#define PRESUPUESTO_BYTES 1000000000UL

struct puzle {
  unsigned long bytes_base;
  unsigned int columna[BASE + 1];
  unsigned int posicion[BASE + 1];
  unsigned long suma[BASE + 1];
  int imprimir;
  unsigned int *inicio_columna;
  unsigned char *sumandos_por_columna;
  unsigned char *resultado_por_columna;
  char **palabras;
  unsigned int *largos;
  unsigned int cantidad_palabras;
  unsigned int largo_maximo;
  unsigned char digitos_asignados[BASE];
  unsigned char digitos_usados[BASE];
  char letras_distintas[BASE];
  unsigned char cantidad_letras;
};


void Mostrar(struct puzle *p) {
  unsigned int i;

  for (i = 0; i < p->cantidad_letras; i = i + 1) {
    printf("%c=%d ", p->letras_distintas[i], p->digitos_asignados[i]);
  }
  printf("\n");
}
