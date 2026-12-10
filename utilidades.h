/*****************************************************
 *
 * utilidades.h : Lectura, preparacion y medicion
 *
 * Programmers: E. Contreras V. y N. Diaz G.
 *
 * Santiago de Chile, 9/12/2026
 *
 ****************************************************/

int LeerLinea(FILE *archivo, char **linea, unsigned int *capacidad, unsigned long *bytes_base) {
  fpos_t inicio;
  unsigned long largo, bytes_por_palabra;
  int caracter;

  if (fgetpos(archivo, &inicio) != 0) {
    perror("Posicion del archivo de entrada");
    return -1;
  }
  largo = 0;
  *capacidad = 1;
  caracter = fgetc(archivo);
  while (caracter != EOF && caracter != '\n') {
    largo = largo + 1;
    if (largo >= PRESUPUESTO_BYTES) {
      fprintf(stderr, "La linea por si sola excede la memoria disponible.\n");
      return -1;
    }
    if (caracter == '+' || caracter == '=') {
      *capacidad = *capacidad + 1;
    }
    caracter = fgetc(archivo);
  }
  if (ferror(archivo)) {
    perror("Lectura");
    return -1;
  }
  if (caracter == EOF && largo == 0) {
    return 0;
  }
  bytes_por_palabra = sizeof(char *) + sizeof(unsigned int);
  if (*capacidad > (PRESUPUESTO_BYTES - largo - 1) / bytes_por_palabra) {
    fprintf(stderr, "El texto y los arreglos de palabras exceden el presupuesto.\n");
    return -1;
  }
  *bytes_base = largo + 1 + *capacidad * bytes_por_palabra;
  if (fsetpos(archivo, &inicio) != 0) {
    perror("Posicion del archivo de entrada");
    return -1;
  }
  *linea = calloc(largo + 1, sizeof(char));
  if (!*linea) {
    perror("Reserva de la linea");
    return -1;
  }
  if (fread(*linea, 1, largo, archivo) != largo || fgetc(archivo) != caracter ||
      ferror(archivo)) {
    fprintf(stderr, "No se pudo releer la misma linea del archivo.\n");
    free(*linea);
    return -1;
  }
  if (largo > 0 && (*linea)[largo - 1] == '\r') {
    (*linea)[largo - 1] = '\0';
  }
  return 1;
}

int SepararPalabras(struct puzle *caso, char *texto) {
  unsigned int i;
  char *fin;

  caso->palabras = calloc(caso->cantidad_palabras, sizeof(char *));
  caso->largos = calloc(caso->cantidad_palabras, sizeof(unsigned int));
  if (!caso->palabras || !caso->largos) {
    perror("Reserva de palabras");
    return 0;
  }
  for (i = 0; i < caso->cantidad_palabras; i = i + 1) {
    caso->palabras[i] = texto;
    fin = strpbrk(texto, "+=");
    if (fin != NULL) {
      *fin = '\0';
    }
    caso->largos[i] = strlen(texto);
    if (caso->largos[i] > caso->largo_maximo) {
      caso->largo_maximo = caso->largos[i];
    }
    if (fin != NULL) {
      texto = fin + 1;
    }
  }
  return 1;
}

int RegistrarLetra(struct puzle *caso, char letra) {
  unsigned int i;

  for (i = 0; i < caso->cantidad_letras; i = i + 1) {
    if (caso->letras_distintas[i] == letra) {
      return 1;
    }
  }
  if (caso->cantidad_letras == BASE) {
    return 0;
  }
  caso->letras_distintas[caso->cantidad_letras] = letra;
  caso->cantidad_letras = caso->cantidad_letras + 1;
  return 1;
}

void IndexarPalabras(struct puzle *caso) {
  unsigned int palabra, posicion, indice;
  char letra;

  for (palabra = 0; palabra < caso->cantidad_palabras; palabra = palabra + 1) {
    for (posicion = 0; posicion < caso->largos[palabra]; posicion = posicion + 1) {
      letra = caso->palabras[palabra][posicion];
      for (indice = 0; indice < caso->cantidad_letras; indice = indice + 1) {
        if (caso->letras_distintas[indice] == letra) {
          caso->palabras[palabra][posicion] = indice;
          break;
        }
      }
    }
  }
}

int RegistrarPorAparicion(struct puzle *caso) {
  unsigned int palabra, posicion;

  for (palabra = 0; palabra < caso->cantidad_palabras; palabra = palabra + 1) {
    for (posicion = 0; posicion < caso->largos[palabra]; posicion = posicion + 1) {
      if (!RegistrarLetra(caso, caso->palabras[palabra][posicion])) {
        return 0;
      }
    }
  }
  return 1;
}


int RegistrarPorColumnas(struct puzle *caso) {
  unsigned int columna, palabra, largo;

  for (columna = 0; columna < caso->largo_maximo; columna = columna + 1) {
    for (palabra = 0; palabra < caso->cantidad_palabras; palabra = palabra + 1) {
      largo = caso->largos[palabra];
      if (columna < largo) {
        if (!RegistrarLetra(caso, caso->palabras[palabra][largo - columna - 1])) {
          return 0;
        }
      }
    }
  }
  return 1;
}


int Medir(FILE *archivo, unsigned long linea, unsigned int version, int imprimir,
          unsigned long veces) {
  struct puzle p = {0};
  clock_t inicio, lectura, listo, fin;
  char *texto;
  int estado, posible;
  unsigned long soluciones, i;

  inicio = clock();
  estado = LeerLinea(archivo, &texto, &p.cantidad_palabras, &p.bytes_base);
  if (estado < 1) {
    return estado;
  }
  if (*texto == '\0') {
    free(texto);
    return 1;
  }
  lectura = clock();
  posible = 0;
  soluciones = 0;
  estado = SepararPalabras(&p, texto);
  if (estado) {
    if (version < 2) {
      posible = RegistrarPorAparicion(&p);
    } else {
      posible = RegistrarPorColumnas(&p);
    }
    if (posible && version > 0) {
      IndexarPalabras(&p);
    }
    if (posible) {
      estado = PREPARAR_CASO(&p);
    }
  }
  listo = clock();
  if (estado && posible) {
    for (i = 0; i < veces; i = i + 1) {
      soluciones = Buscar(&p, 0);
    }
  }
  fin = clock();
  if (inicio == -1 || lectura < inicio || listo < lectura || fin < listo) {
    fprintf(stderr, "Reloj de CPU no disponible.\n");
    estado = 0;
  }
  if (estado) {
    printf("%02u,%lu,%u,%u,", version, linea, p.cantidad_palabras - 1, p.largo_maximo);
    if (posible) {
      printf("%d,", p.cantidad_letras);
    } else {
      printf(">10,");
    }
    printf("%lu,%.12f,%.12f,%.12f\n", soluciones,
           1.0 * (lectura - inicio) / CLOCKS_PER_SEC,
           1.0 * (listo - lectura) / CLOCKS_PER_SEC,
           1.0 * (fin - listo) / CLOCKS_PER_SEC / veces);
    if (imprimir && posible) {
      p.imprimir = 1;
      Buscar(&p, 0);
    }
  }
  free(p.inicio_columna);
  free(p.sumandos_por_columna);
  free(p.resultado_por_columna);
  free(p.largos);
  free(p.palabras);
  free(texto);
  if (!estado) {
    return -1;
  }
  return 1;
}

int Ejecutar(int argc, char *argv[], unsigned int version) {
  FILE *archivo;
  unsigned long linea, veces;
  int estado, imprimir;

  if (argc < 2 || argc > 3) {
    fprintf(stderr, "Uso: %s archivo [count|all|repeticiones]\n", argv[0]);
    return 1;
  }
  imprimir = 0;
  veces = 1;
  if (argc == 3 && strcmp(argv[2], "count") != 0) {
    imprimir = strcmp(argv[2], "all") == 0;
    if (!imprimir) {
      veces = strtoul(argv[2], NULL, 10);
      if (!veces || strspn(argv[2], "0123456789") != strlen(argv[2])) {
        return 1;
      }
    }
  }
  archivo = fopen(argv[1], "rb");
  if (archivo == NULL) {
    perror(argv[1]);
    return 1;
  }
  printf("version,linea,sumandos,largo,letras,soluciones,lectura_s,preparacion_s,busqueda_s\n");
  linea = 1;
  estado = 1;
  while (estado == 1) {
    estado = Medir(archivo, linea, version, imprimir, veces);
    linea = linea + 1;
  }
  fclose(archivo);
  if (fflush(stdout) == EOF || ferror(stdout)) {
    perror("Salida CSV");
    return 1;
  }
  return estado < 0;
}
