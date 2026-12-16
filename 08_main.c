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

#define BASE 10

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

unsigned long required_memory(struct puzzle *p, unsigned int len) {
  unsigned long bytes, words;

  words = p->num_words;

  bytes = sizeof(struct puzzle) + len + 1;
  return bytes + 2 * words * sizeof(unsigned int);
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

int prepare_puzzle(struct puzzle *p, char *text) {
  unsigned int i, j, position;
  unsigned char idx;

  split_words(p, text);
  for (j = 0; j < p->max_len; j = j + 1) {
    for (i = 0; i < p->num_words; i = i + 1) {
      if (j < p->word_len[i]) {
        position = p->start[i] + p->word_len[i] - j - 1;
        idx = register_char(p, text[position]);
        if (idx == BASE) {
          return 0;
        }
        text[position] = idx;
      }
    }
  }
  return 1;
}

int verify_columns(struct puzzle *p, unsigned char level, unsigned int *column, unsigned int *position, unsigned int *sum) {
  unsigned int i, result, len;
  unsigned char ch_idx;

  result = p->num_words - 1;
  while (*column < p->max_len) {
    for (i = *position; i < result; i = i + 1) {
      len = p->word_len[i];
      if (*column < len) {
        ch_idx = p->text[p->start[i] + len - *column - 1];
        if (ch_idx >= level) {
          *position = i;
          return BASE;
        }
        *sum = *sum + p->assigned_digits[ch_idx];
      }
    }
    len = p->word_len[result];
    if (*column < len) {
      ch_idx = p->text[p->start[result] + len - *column - 1];
      if (ch_idx >= level) {
        *position = result;
        return *sum % BASE;
      }
      if (p->assigned_digits[ch_idx] != *sum % BASE) {
        return -1;
      }
    } else if (*sum % BASE != 0) {
      return -1;
    }
    *column = *column + 1;
    *position = 0;
    *sum = *sum / BASE;
  }
  if (*sum != 0) {
    return -1;
  }
  return BASE;
}

int backtrack(struct puzzle *p, unsigned char level, unsigned int column, unsigned int position, unsigned int sum) {
  unsigned char d, end;
  int option;

  option = verify_columns(p, level, &column, &position, &sum);
  if (option < 0) {
    return 0;
  }
  if (level == p->num_unique) {
    return 1;
  }
  d = 0;
  end = BASE;
  if (option < BASE) {
    d = option;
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

int solve_puzzle(struct puzzle *p) {
  return backtrack(p, 0, 0, 0, 0);
}

#include "utilidades.h"

int main(int argc, char *argv[]) {
  FILE *file;
  struct puzzle *p;
  char *text;
  unsigned int len, words, longest;
  unsigned long line, bytes;
  int status, valid, found;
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

  printf("version,linea,sumandos,largo,letras,encontrada,lectura_s,preparacion_s,busqueda_s,bytes_solicitados,asignacion\n");
  line = 0;
  while (1) {
    start = clock();
    status = measure_line(file, &len, &words, &longest);
    if (status == 0) {
      break;
    }
    if (status < 0) {
      fclose(file);
      return 1;
    }
    line = line + 1;
    if (len == 0) {
      continue;
    }

    p = calloc(1, sizeof(struct puzzle));
    if (p == NULL) {
      fclose(file);
      return 1;
    }
    p->num_words = words;
    p->max_len = longest;
    text = calloc(len + 1, sizeof(char));
    if (text == NULL || !read_text(file, text, len)) {
      free(text);
      free(p);
      fclose(file);
      return 1;
    }
    bytes = required_memory(p, len);
    read_time = clock();

    p->start = calloc(words, sizeof(unsigned int));
    p->word_len = calloc(words, sizeof(unsigned int));
    if (p->start == NULL || p->word_len == NULL) {
      free(p->start);
      free(p->word_len);
      free(text);
      free(p);
      fclose(file);
      return 1;
    }
    valid = prepare_puzzle(p, text);
    ready = clock();

    found = 0;
    if (valid) {
      found = solve_puzzle(p);
    }
    end = clock();

    printf("08,%lu,%u,%u,", line, words - 1, longest);
    print_result(p, found, valid, bytes, read_time - start, ready - read_time, end - ready);

    free(p->start);
    free(p->word_len);
    free(text);
    free(p);
  }
  fclose(file);
  return 0;
}
