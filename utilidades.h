/*****************************************************
 *
 * utilidades.h : Lectura, medicion y salida por caso
 *
 * Programmers: E. Contreras V. y N. Diaz G.
 *
 ****************************************************/

#define PRESUPUESTO_BYTES 1000000000UL

int Dimensionar(FILE *archivo, unsigned int *largo, unsigned int *palabras, unsigned int *maximo) {
  int caracter;
  unsigned int actual;
  long inicio;

  inicio = ftell(archivo);
  if (inicio < 0) {
    return -1;
  }
  *largo = 0;
  *palabras = 1;
  *maximo = 0;
  actual = 0;
  caracter = fgetc(archivo);
  while (caracter != EOF && caracter != '\n' && caracter != '\r') {
    if (*largo >= PRESUPUESTO_BYTES - 1) {
      fprintf(stderr, "La linea excede el presupuesto de memoria.\n");
      return -1;
    }
    *largo = *largo + 1;
    if (caracter == '+' || caracter == '=') {
      *palabras = *palabras + 1;
      actual = 0;
    } else {
      actual = actual + 1;
      if (actual > *maximo) {
        *maximo = actual;
      }
    }
    caracter = fgetc(archivo);
  }
  if (ferror(archivo)) {
    return -1;
  }
  if (caracter == EOF && *largo == 0) {
    return 0;
  }
  if (fseek(archivo, inicio, SEEK_SET) != 0) {
    return -1;
  }
  return 1;
}

char *LeerTexto(FILE *archivo, unsigned int largo) {
  char *texto;
  int caracter;

  texto = calloc(largo + 1, sizeof(char));
  if (texto == NULL) {
    return NULL;
  }
  if (fread(texto, sizeof(char), largo, archivo) != largo) {
    free(texto);
    return NULL;
  }
  caracter = fgetc(archivo);
  if (caracter == '\r') {
    caracter = fgetc(archivo);
  }
  if ((caracter != '\n' && caracter != EOF) || ferror(archivo)) {
    free(texto);
    return NULL;
  }
  return texto;
}

void Mostrar(struct puzle *p, int encontrada) {
  unsigned char i;

  if (!encontrada) {
    printf("-1\n");
    return;
  }
  for (i = 0; i < p->cantidad_letras; i = i + 1) {
    if (i > 0) {
      printf(" ");
    }
    printf("%c=%d", p->letras_distintas[i], p->digitos_asignados[i]);
  }
  printf("\n");
}

int Medir(FILE *archivo, unsigned long linea, unsigned int version, unsigned int veces) {
  struct puzle *p;
  char *texto;
  unsigned int largo, palabras, maximo, i;
  unsigned long memoria;
  clock_t inicio, lectura, listo, fin;
  int estado, encontrada;

  inicio = clock();
  estado = Dimensionar(archivo, &largo, &palabras, &maximo);
  if (estado != 1) {
    return estado;
  }
  p = calloc(1, sizeof(struct puzle));
  if (p == NULL) {
    perror("Reserva del puzle");
    return -1;
  }
  p->cantidad_palabras = palabras;
  p->largo_maximo = maximo;
  memoria = MemoriaNecesaria(p, largo);
  if (memoria > PRESUPUESTO_BYTES) {
    fprintf(stderr, "La reserva excede el presupuesto de memoria.\n");
    free(p);
    return -1;
  }
  texto = LeerTexto(archivo, largo);
  if (texto == NULL) {
    perror("Lectura o reserva del texto");
    free(p);
    return -1;
  }
  if (largo == 0) {
    free(texto);
    free(p);
    return 1;
  }
  lectura = clock();
  estado = Preparar(p, texto);
  if (estado < 0) {
    perror("Reserva de datos");
    Liberar(p);
    free(texto);
    return -1;
  }
  if (version == 6) {
    free(texto);
    texto = NULL;
  }
  encontrada = 0;
  listo = clock();
  if (estado == 1) {
    for (i = 0; i < veces; i = i + 1) {
      memset(p->digitos_usados, 0, sizeof(p->digitos_usados));
      memset(p->digitos_asignados, 0, sizeof(p->digitos_asignados));
      encontrada = Resolver(p);
    }
  }
  fin = clock();
  if (inicio == -1 || lectura < inicio || listo < lectura || fin < listo) {
    fprintf(stderr, "Error del reloj de CPU.\n");
    Liberar(p);
    free(texto);
    return -1;
  }
  printf("%02u,%lu,%u,%u,", version, linea, palabras - 1, maximo);
  if (estado == 0) {
    printf(">10,");
  } else {
    printf("%d,", p->cantidad_letras);
  }
  printf("%d,%.12f,", encontrada, 1.0 * (lectura - inicio) / CLOCKS_PER_SEC);
  printf("%.12f,", 1.0 * (listo - lectura) / CLOCKS_PER_SEC);
  printf("%.12f,%lu,", 1.0 * (fin - listo) / CLOCKS_PER_SEC / veces, memoria);
  Mostrar(p, encontrada);
  Liberar(p);
  free(texto);
  return 1;
}

int Ejecutar(int argc, char *argv[], unsigned int version) {
  FILE *archivo;
  unsigned long linea, veces;
  int estado;

  if (argc < 2 || argc > 3 || sizeof(unsigned long) < 8 || sizeof(unsigned int) < 4) {
    fprintf(stderr, "Uso en Linux de 64 bits: %s archivo [repeticiones]\n", argv[0]);
    return 1;
  }
  veces = 1;
  if (argc == 3) {
    veces = strtoul(argv[2], NULL, 10);
    if (veces == 0 || veces > 4294967295UL || strspn(argv[2], "0123456789") != strlen(argv[2])) {
      return 1;
    }
  }
  archivo = fopen(argv[1], "rb");
  if (archivo == NULL) {
    perror(argv[1]);
    return 1;
  }
  printf("version,linea,sumandos,largo,letras,encontrada,lectura_s,preparacion_s,busqueda_s,bytes_solicitados,asignacion\n");
  estado = 1;
  linea = 1;
  while (estado == 1) {
    estado = Medir(archivo, linea, version, veces);
    if (estado < 0) {
      fprintf(stderr, "Error procesando la linea %lu.\n", linea);
    }
    linea = linea + 1;
  }
  fclose(archivo);
  if (fflush(stdout) == EOF || ferror(stdout)) {
    return 1;
  }
  return estado < 0;
}
