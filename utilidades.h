/*****************************************************
 *
 * utilidades.h : Lectura, medicion y salida por caso
 *
 * Programmers: E. Contreras V. y N. Diaz G.
 *
 ****************************************************/

#define MEMORY_LIMIT 1000000000UL

int measure_line(FILE *file, unsigned int *len, unsigned int *words, unsigned int *longest) {
  int ch;
  unsigned int current;
  long start;

  start = ftell(file);
  if (start < 0) {
    return -1;
  }
  *len = 0;
  *words = 1;
  *longest = 0;
  current = 0;
  ch = fgetc(file);
  while (ch != EOF && ch != '\n' && ch != '\r') {
    if (*len >= MEMORY_LIMIT - 1) {
      fprintf(stderr, "La linea excede el presupuesto de memoria.\n");
      return -1;
    }
    *len = *len + 1;
    if (ch == '+' || ch == '=') {
      *words = *words + 1;
      current = 0;
    } else {
      current = current + 1;
      if (current > *longest) {
        *longest = current;
      }
    }
    ch = fgetc(file);
  }
  if (ferror(file)) {
    return -1;
  }
  if (ch == EOF && *len == 0) {
    return 0;
  }
  if (fseek(file, start, SEEK_SET) != 0) {
    return -1;
  }
  return 1;
}

char *read_text(FILE *file, unsigned int len) {
  char *text;
  int ch;

  text = calloc(len + 1, sizeof(char));
  if (text == NULL) {
    return NULL;
  }
  if (fread(text, sizeof(char), len, file) != len) {
    free(text);
    return NULL;
  }
  ch = fgetc(file);
  if (ch == '\r') {
    ch = fgetc(file);
  }
  if ((ch != '\n' && ch != EOF) || ferror(file)) {
    free(text);
    return NULL;
  }
  return text;
}

void print_solution(struct puzzle *p, int found) {
  unsigned char i;

  if (!found) {
    printf("-1\n");
    return;
  }
  for (i = 0; i < p->num_unique; i = i + 1) {
    if (i > 0) {
      printf(" ");
    }
    printf("%c=%d", p->unique_chars[i], p->assigned_digits[i]);
  }
  printf("\n");
}

int measure_case(FILE *file, unsigned long line, char *version, unsigned int repetitions) {
  struct puzzle *p;
  char *text;
  unsigned int len, words, longest, i;
  unsigned long bytes;
  clock_t start, read_time, ready, end;
  int status, found;

  start = clock();
  status = measure_line(file, &len, &words, &longest);
  if (status != 1) {
    return status;
  }
  p = calloc(1, sizeof(struct puzzle));
  if (p == NULL) {
    perror("Reserva del puzle");
    return -1;
  }
  p->num_words = words;
  p->max_len = longest;
  bytes = required_memory(p, len);
  if (bytes > MEMORY_LIMIT) {
    fprintf(stderr, "La reserva excede el presupuesto de memoria.\n");
    free(p);
    return -1;
  }
  text = read_text(file, len);
  if (text == NULL) {
    perror("Lectura o reserva del texto");
    free(p);
    return -1;
  }
  if (len == 0) {
    free(text);
    free(p);
    return 1;
  }
  read_time = clock();
  status = prepare_puzzle(p, text);
  if (status < 0) {
    perror("Reserva de datos");
    free_puzzle(p);
    free(text);
    return -1;
  }
  if (strcmp(version, "06") == 0) {
    free(text);
    text = NULL;
  }
  found = 0;
  ready = clock();
  if (status == 1) {
    for (i = 0; i < repetitions; i = i + 1) {
      memset(p->used_digits, 0, sizeof(p->used_digits));
      memset(p->assigned_digits, 0, sizeof(p->assigned_digits));
      found = solve_puzzle(p);
    }
  }
  end = clock();
  if (start == -1 || read_time < start || ready < read_time || end < ready) {
    fprintf(stderr, "Error del reloj de CPU.\n");
    free_puzzle(p);
    free(text);
    return -1;
  }
  printf("%s,%lu,%u,%u,", version, line, words - 1, longest);
  if (status == 0) {
    printf(">10,");
  } else {
    printf("%d,", p->num_unique);
  }
  printf("%d,%.12f,", found, 1.0 * (read_time - start) / CLOCKS_PER_SEC);
  printf("%.12f,", 1.0 * (ready - read_time) / CLOCKS_PER_SEC);
  printf("%.12f,%lu,", 1.0 * (end - ready) / CLOCKS_PER_SEC / repetitions, bytes);
  print_solution(p, found);
  free_puzzle(p);
  free(text);
  return 1;
}

int run(int argc, char *argv[], char *version) {
  FILE *file;
  unsigned long line, repetitions;
  int status;

  if (argc < 2 || argc > 3 || sizeof(unsigned long) < 8 || sizeof(unsigned int) < 4) {
    fprintf(stderr, "Uso en Linux de 64 bits: %s archivo [repeticiones]\n", argv[0]);
    return 1;
  }
  repetitions = 1;
  if (argc == 3) {
    repetitions = strtoul(argv[2], NULL, 10);
    if (repetitions == 0 || repetitions > 4294967295UL || strspn(argv[2], "0123456789") != strlen(argv[2])) {
      return 1;
    }
  }
  file = fopen(argv[1], "rb");
  if (file == NULL) {
    perror(argv[1]);
    return 1;
  }
  printf("version,linea,sumandos,largo,letras,encontrada,lectura_s,preparacion_s,busqueda_s,bytes_solicitados,asignacion\n");
  status = 1;
  line = 1;
  while (status == 1) {
    status = measure_case(file, line, version, repetitions);
    if (status < 0) {
      fprintf(stderr, "Error procesando la linea %lu.\n", line);
    }
    line = line + 1;
  }
  fclose(file);
  if (fflush(stdout) == EOF || ferror(stdout)) {
    return 1;
  }
  return status < 0;
}
