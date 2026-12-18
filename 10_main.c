/*****************************************************
 *
 * 10_main.c : Matriz contigua desde las unidades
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
#define NO_LETTER BASE

struct puzzle {
  unsigned char *matrix;
  unsigned int num_words;
  unsigned int max_len;
  unsigned char assigned_digits[BASE];
  unsigned char used_digits[BASE];
  char unique_chars[BASE];
  unsigned char num_unique;
};

struct stack {
  unsigned int column[BASE + 1];
  unsigned int position[BASE + 1];
  unsigned int sum[BASE + 1];
  unsigned char next_digit[BASE + 1];
  unsigned char end[BASE + 1];
};

unsigned long nodes;

/*
 *
 */
unsigned long required_memory(struct puzzle *p, unsigned int len) {
  return sizeof(struct puzzle) + len + 1 +
         p->num_words * sizeof(unsigned char) * p->max_len;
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
void prepare_puzzle(struct puzzle *p, char *text) {
  unsigned int i, j, start, word, len;
  unsigned long position, cells, words;

  words = p->num_words;
  cells = words * p->max_len;
  start = 0;
  word = 0;
  len = strlen(text);
  for (i = 0; i <= len; i = i + 1) {
    if (text[i] == '+' || text[i] == '=' || text[i] == '\0') {
      for (j = 0; j < i - start; j = j + 1) {
        position = j * words + word;
        p->matrix[position] = text[i - j - 1];
      }
      word = word + 1;
      start = i + 1;
    }
  }
  for (position = 0; position < cells; position = position + 1) {
    if (p->matrix[position] == 0) {
      p->matrix[position] = NO_LETTER;
    } else {
      p->matrix[position] = register_char(p, p->matrix[position]);
    }
  }
}

/*
 *
 */
unsigned char get_char_index(struct puzzle *p, unsigned long column,
                             unsigned int word) {
  return p->matrix[column * p->num_words + word];
}

/*
 *
 */
int verify_columns(struct puzzle *p, struct stack *stack, unsigned char level) {
  unsigned int column, start, sum, i, last_word;
  unsigned char letter;

  column = stack->column[level];
  start = stack->position[level];
  sum = stack->sum[level];
  last_word = p->num_words - 1;
  while (column < p->max_len) {
    for (i = start; i < last_word; i = i + 1) {
      letter = get_char_index(p, column, i);
      if (letter != NO_LETTER) {
        if (letter >= level) {
          stack->column[level + 1] = column;
          stack->position[level + 1] = i;
          stack->sum[level + 1] = sum;
          return UNKNOWN;
        }
        sum = sum + p->assigned_digits[letter];
      }
    }
    letter = get_char_index(p, column, last_word);
    if (letter == NO_LETTER) {
      if (sum % BASE != 0) {
        return CONFLICT;
      }
    } else {
      if (letter >= level) {
        stack->column[level + 1] = column;
        stack->position[level + 1] = last_word;
        stack->sum[level + 1] = sum;
        return sum % BASE;
      }
      if (p->assigned_digits[letter] != sum % BASE) {
        return CONFLICT;
      }
    }
    column = column + 1;
    sum = sum / BASE;
    start = 0;
  }
  if (sum != 0) {
    return CONFLICT;
  }
  return UNKNOWN;
}

/*
 *
 */
int solve_puzzle(struct puzzle *p) {
  struct stack stack;
  unsigned char level, d;
  int entering, check;

  level = 0;
  stack.column[0] = 0;
  stack.position[0] = 0;
  stack.sum[0] = 0;
  entering = 1;
  while (1) {
    if (entering) {
      nodes = nodes + 1;
      check = verify_columns(p, &stack, level);
      stack.next_digit[level] = 0;
      stack.end[level] = 0;
      if (check != CONFLICT) {
        if (level == p->num_unique) {
          return 1;
        }
        if (check != UNKNOWN) {
          stack.next_digit[level] = check;
          stack.end[level] = check + 1;
        } else {
          stack.end[level] = BASE;
        }
      }
    }
    d = stack.next_digit[level];
    while (d < stack.end[level] && p->used_digits[d]) {
      d = d + 1;
    }
    if (d < stack.end[level]) {
      stack.next_digit[level] = d + 1;
      p->assigned_digits[level] = d;
      p->used_digits[d] = 1;
      level = level + 1;
      entering = 1;
    } else {
      if (level == 0) {
        return 0;
      }
      level = level - 1;
      d = p->assigned_digits[level];
      p->used_digits[d] = 0;
      entering = 0;
    }
  }
}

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

    p->matrix = calloc(words, longest);
    prepare_puzzle(p, text);
    free(text);
    ready = clock();

    nodes = 0;
    found = solve_puzzle(p);
    end = clock();

    printf("10,%lu,%u,%u,%d,%d,", line, words - 1, longest, p->num_unique,
           found);
    print_time(read_time - start);
    print_time(ready - read_time);
    print_time(end - ready);
    printf("%lu,%lu,", nodes, bytes);
    print_solution(p->unique_chars, p->assigned_digits, p->num_unique, found);

    free(p->matrix);
    free(p);
  }
  fclose(file);
  return 0;
}
