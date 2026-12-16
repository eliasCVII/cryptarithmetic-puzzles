/*****************************************************
 *
 * utilidades.h : Lectura, medicion y salida por caso
 *
 * Programmers: E. Contreras V. y N. Diaz G.
 *
 ****************************************************/

int measure_line(FILE *file, unsigned int *len, unsigned int *words, unsigned int *longest) {
  long start;
  unsigned int current;
  const unsigned int max_uint = (unsigned int)-1;
  int ch;

  start = ftell(file);
  ch = fgetc(file);
  if (ch == EOF) {
    return 0;
  }
  if (start < 0) {
    return -1;
  }
  *len = 0;
  *words = 1;
  *longest = 0;
  current = 0;
  while (ch != EOF && ch != '\n' && ch != '\r') {
    if (*len == max_uint - 1) {
      return -1;
    }
    *len = *len + 1;
    if (ch == '+' || ch == '=') {
      /* La suma de una columna y su acarreo deben caber en unsigned int. */
      if (*words > max_uint / BASE) {
        return -1;
      }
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
  if (*len == 0) {
    if (ch == '\r' && fgetc(file) != '\n') {
      return -1;
    }
    return 1;
  }
  if (fseek(file, start, SEEK_SET) != 0) {
    return -1;
  }
  return 1;
}

int read_text(FILE *file, char *text, unsigned int len) {
  int ch;

  if (fread(text, sizeof(char), len, file) != len) {
    return 0;
  }
  text[len] = '\0';
  ch = fgetc(file);
  if (ch == '\r') {
    ch = fgetc(file);
  }
  return ch == '\n' || ch == EOF;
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

void print_time(clock_t ticks) {
  unsigned long seconds, fraction;
  int i;

  seconds = ticks / CLOCKS_PER_SEC;
  fraction = ticks % CLOCKS_PER_SEC;
  printf("%lu.", seconds);
  for (i = 0; i < 12; i = i + 1) {
    fraction = fraction * 10;
    printf("%lu", fraction / CLOCKS_PER_SEC);
    fraction = fraction % CLOCKS_PER_SEC;
  }
  printf(",");
}

void print_result(struct puzzle *p, int found, int valid, unsigned long bytes,
                  clock_t reading, clock_t preparation, clock_t search) {
  if (valid) {
    printf("%d,", p->num_unique);
  } else {
    printf(">10,");
  }
  printf("%d,", found);
  print_time(reading);
  print_time(preparation);
  print_time(search);
  printf("%lu,", bytes);
  print_solution(p, found);
}
