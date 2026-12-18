/*****************************************************
 *
 * 08_main.c : Verificacion iterativa con busqueda recursiva
 *
 * Programmers: E. Contreras V. y N. Diaz G.
 *
 ****************************************************/

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "utilidades.h"

#define BASE 10
#define CONFLICT -1
#define UNKNOWN BASE

struct puzzle {
  char *text;
  unsigned int *start;
  unsigned int *word_len;
  unsigned int num_words;
  unsigned int max_len;
  unsigned char assigned_digits[BASE];
  unsigned char used_digits[BASE];
  char unique_chars[BASE];
  unsigned char num_unique;
};

unsigned long nodes;

/*
 *
 */
unsigned long required_memory(struct puzzle *p, unsigned int len) {
  return sizeof(struct puzzle) + len + 1 +
         2 * p->num_words * sizeof(unsigned int);
}

/*
 *
 */
unsigned char register_char(struct puzzle *p, char ch) {
  unsigned char i;

  for (i = 0; i < p->num_unique; i = i + 1) {
    if (p->unique_chars[i] == ch) {
      return i;
    }
  }
  p->unique_chars[i] = ch;
  p->num_unique = i + 1;
  return i;
}

/*
 *
 */
void split_words(struct puzzle *p, char *text) {
  unsigned int i, j;

  p->text = text;
  j = 0;
  for (i = 0; text[i] != '\0'; i = i + 1) {
    if (text[i] == '+' || text[i] == '=') {
      p->word_len[j] = i - p->start[j];
      j = j + 1;
      p->start[j] = i + 1;
    }
  }
  p->word_len[j] = i - p->start[j];
}

/*
 *
 */
void prepare_puzzle(struct puzzle *p, char *text) {
  unsigned int i, j, position;

  split_words(p, text);
  for (j = 0; j < p->max_len; j = j + 1) {
    for (i = 0; i < p->num_words; i = i + 1) {
      if (j < p->word_len[i]) {
        position = p->start[i] + p->word_len[i] - j - 1;
        text[position] = register_char(p, text[position]);
      }
    }
  }
}

/*
 *
 */
int verify_columns(struct puzzle *p, unsigned char level, unsigned int *column,
                   unsigned int *position, unsigned int *sum) {
  unsigned int i, last_word, len;
  unsigned char letter;

  last_word = p->num_words - 1;
  while (*column < p->max_len) {
    for (i = *position; i < last_word; i = i + 1) {
      len = p->word_len[i];
      if (*column < len) {
        letter = p->text[p->start[i] + len - *column - 1];
        if (letter >= level) {
          *position = i;
          return UNKNOWN;
        }
        *sum = *sum + p->assigned_digits[letter];
      }
    }
    len = p->word_len[last_word];
    if (*column < len) {
      letter = p->text[p->start[last_word] + len - *column - 1];
      if (letter >= level) {
        *position = last_word;
        return *sum % BASE;
      }
      if (p->assigned_digits[letter] != *sum % BASE) {
        return CONFLICT;
      }
    } else if (*sum % BASE != 0) {
      return CONFLICT;
    }
    *column = *column + 1;
    *position = 0;
    *sum = *sum / BASE;
  }
  if (*sum != 0) {
    return CONFLICT;
  }
  return UNKNOWN;
}

/*
 *
 */
int backtrack(struct puzzle *p, unsigned char level, unsigned int column,
              unsigned int position, unsigned int sum) {
  unsigned char d, end;
  int check;

  nodes = nodes + 1;
  check = verify_columns(p, level, &column, &position, &sum);
  if (check == CONFLICT) {
    return 0;
  }
  if (level == p->num_unique) {
    return 1;
  }
  d = 0;
  end = BASE;
  if (check != UNKNOWN) {
    d = check;
    end = d + 1;
  }
  while (d < end) {
    if (!p->used_digits[d]) {
      p->assigned_digits[level] = d;
      p->used_digits[d] = 1;
      if (backtrack(p, level + 1, column, position, sum)) {
        return 1;
      }
      p->used_digits[d] = 0;
    }
    d = d + 1;
  }
  return 0;
}

/*
 *
 */
int solve_puzzle(struct puzzle *p) { return backtrack(p, 0, 0, 0, 0); }

/*
 *
 */
int main(int argc, char *argv[]) {
  FILE *file;
  struct puzzle *p;
  char *text;
  unsigned int len, words, longest;
  unsigned long line, bytes;
  int found;
  clock_t start, read_time, ready, end;

  if (argc != 2) {
    printf("Uso: %s archivo.txt\n", argv[0]);
    return 1;
  }
  file = fopen(argv[1], "r");
  if (file == NULL) {
    printf("No se pudo abrir %s\n", argv[1]);
    return 1;
  }
  printf("version,linea,sumandos,largo,letras,encontrada,lectura_s,preparacion_"
         "s,busqueda_s,nodos,bytes_solicitados,asignacion\n");
  line = 0;
  while (1) {
    start = clock();
    if (!measure_line(file, &len, &words, &longest)) {
      break;
    }
    line = line + 1;
    text = calloc(len + 1, sizeof(char));
    read_text(file, text, len);
    p = calloc(1, sizeof(struct puzzle));
    p->num_words = words;
    p->max_len = longest;
    bytes = required_memory(p, len);
    read_time = clock();

    p->start = calloc(words, sizeof(unsigned int));
    p->word_len = calloc(words, sizeof(unsigned int));
    prepare_puzzle(p, text);
    ready = clock();

    nodes = 0;
    found = solve_puzzle(p);
    end = clock();

    printf("08,%lu,%u,%u,%d,%d,", line, words - 1, longest, p->num_unique,
           found);
    print_time(read_time - start);
    print_time(ready - read_time);
    print_time(end - ready);
    printf("%lu,%lu,", nodes, bytes);
    print_solution(p->unique_chars, p->assigned_digits, p->num_unique, found);

    free(p->start);
    free(p->word_len);
    free(text);
    free(p);
  }
  fclose(file);
  return 0;
}
