/*****************************************************
 *
 * 06_main.c : Matriz contigua desde las unidades
 *
 * Programmers: E. Contreras V. y N. Diaz G.
 *
 ****************************************************/

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define BASE 10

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

unsigned long required_memory(struct puzzle *p, unsigned int len) {
  unsigned long bytes, words;

  words = p->num_words;

  bytes = sizeof(struct puzzle) + len + 1;
  return bytes + words * p->max_len * sizeof(unsigned char);
}

void free_puzzle(struct puzzle *p) {
  free(p->matrix);
  free(p);
}

unsigned char register_char(struct puzzle *p, char ch) {
  unsigned char i;

  for (i = 0; i < p->num_unique; i = i + 1) {
    if (p->unique_chars[i] == ch) {
      return i;
    }
  }
  if (i == BASE) {
    return BASE;
  }
  p->unique_chars[i] = ch;
  p->num_unique = i + 1;
  return i;
}

int prepare_puzzle(struct puzzle *p, char *text) {
  unsigned int i, j, start, word, position, cells, len;
  unsigned char idx;

  cells = p->num_words * p->max_len;
  p->matrix = calloc(cells, sizeof(unsigned char));
  if (p->matrix == NULL) {
    return -1;
  }
  start = 0;
  word = 0;
  len = strlen(text);
  for (i = 0; i <= len; i = i + 1) {
    if (text[i] == '+' || text[i] == '=' || text[i] == '\0') {
      for (j = 0; j < i - start; j = j + 1) {
        position = j * p->num_words + word;
        p->matrix[position] = text[i - j - 1];
      }
      word = word + 1;
      start = i + 1;
    }
  }
  for (i = 0; i < cells; i = i + 1) {
    if (p->matrix[i] == 0) {
      p->matrix[i] = BASE;
    } else {
      idx = register_char(p, p->matrix[i]);
      if (idx == BASE) {
        return 0;
      }
      p->matrix[i] = idx;
    }
  }
  return 1;
}

unsigned char get_char_index(struct puzzle *p, unsigned int column, unsigned int word) {
  return p->matrix[column * p->num_words + word];
}

int verify_columns(struct puzzle *p, struct stack *stack, unsigned char level) {
  unsigned int column, start, sum, i, result;
  unsigned char ch_idx;

  column = stack->column[level];
  start = stack->position[level];
  sum = stack->sum[level];
  result = p->num_words - 1;
  while (column < p->max_len) {
    for (i = start; i < result; i = i + 1) {
      ch_idx = get_char_index(p, column, i);
      if (ch_idx != BASE) {
        if (ch_idx >= level) {
          stack->column[level + 1] = column;
          stack->position[level + 1] = i;
          stack->sum[level + 1] = sum;
          return BASE;
        }
        sum = sum + p->assigned_digits[ch_idx];
      }
    }
    ch_idx = get_char_index(p, column, result);
    if (ch_idx == BASE) {
      if (sum % BASE != 0) {
        return -1;
      }
    } else {
      if (ch_idx >= level) {
        stack->column[level + 1] = column;
        stack->position[level + 1] = result;
        stack->sum[level + 1] = sum;
        return sum % BASE;
      }
      if (p->assigned_digits[ch_idx] != sum % BASE) {
        return -1;
      }
    }
    column = column + 1;
    sum = sum / BASE;
    start = 0;
  }
  if (sum != 0) {
    return -1;
  }
  return BASE;
}

int solve_puzzle(struct puzzle *p) {
  struct stack stack;
  unsigned char level, d;
  int entering, option;

  level = 0;
  stack.column[0] = 0;
  stack.position[0] = 0;
  stack.sum[0] = 0;
  entering = 1;
  while (1) {
    if (entering) {
      option = verify_columns(p, &stack, level);
      stack.next_digit[level] = 0;
      stack.end[level] = 0;
      if (option >= 0) {
        if (level == p->num_unique) {
          return 1;
        }
        if (option < BASE) {
          stack.next_digit[level] = option;
          stack.end[level] = option + 1;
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

#include "utilidades.h"

int main(int argc, char *argv[]) {
  return run(argc, argv, "06");
}
