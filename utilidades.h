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
  int ch;

  start = ftell(file);
  ch = fgetc(file);
  if (ch == EOF) {
    return 0;
  }
  *len = 0;
  *words = 1;
  *longest = 0;
  current = 0;
  while (ch != EOF && ch != '\n' && ch != '\r') {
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
  fseek(file, start, SEEK_SET);
  return 1;
}

void read_text(FILE *file, char *text, unsigned int len) {
  len = fread(text, sizeof(char), len, file);
  text[len] = '\0';
  if (fgetc(file) == '\r') {
    fgetc(file);
  }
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
  unsigned long us;

  us = ticks;
  printf("%lu.%06lu,", us / CLOCKS_PER_SEC, us % CLOCKS_PER_SEC);
}

void print_result(struct puzzle *p, int found, unsigned long bytes,
                  clock_t reading, clock_t preparation, clock_t search) {
  printf("%d,", p->num_unique);
  printf("%d,", found);
  print_time(reading);
  print_time(preparation);
  print_time(search);
  printf("%lu,", nodes);
  printf("%lu,", bytes);
  print_solution(p, found);
}
