/*****************************************************
 *
 * 07_main.c : Resuelve puzles criptoaritmeticos
 *             usando asignacion de letras y recursividad
 *
 * Programmer:
 *
 * Santiago, 00/11/2026
 *
 ****************************************************/

#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define BASE 10

unsigned long nodes;

struct puzzle {
  char *puzzle; // puntero al inicio de la linea en un archivo de texto
  unsigned int *start; // indices en donde inicia cada palabra del puzle
  unsigned int *word_len;
  unsigned int last_col[BASE + 1];
  unsigned int last_sum[BASE + 1];
  unsigned char assigned_digits[BASE];
  unsigned char used_digits[BASE];
  char unique_chars[BASE];
  unsigned int last_word[BASE + 1];
  unsigned char num_unique;
  unsigned int num_words;
}; // 515 bytes

/*
 *
 */
int parse(char *p, char *puzzle, unsigned int *start) {
  int len, in_word;

  len = 0;
  in_word = 0;
  while (*p) {
    if (isspace(*p) || *p == '+' || *p == '=') {
      *p = '\0';
      p = p + 1;
      in_word = 0;
    } else if (isalnum(*p)) {
      if (!in_word) {
        start[len] = p - puzzle;
        len = len + 1;
        in_word = 1;
      }
      p = p + 1;
    } else {
      return 0;
    }
  }
  return len;
}

/*
 *
 */
int count_words(char *p) {
  int len, in_word;

  len = 0;
  in_word = 0;
  while (*p) {
    if (isspace(*p) || *p == '+' || *p == '=') {
      p = p + 1;
      in_word = 0;
    } else if (isalnum(*p)) {
      if (!in_word) {
        len = len + 1;
        in_word = 1;
      }
      p = p + 1;
    } else {
      return 0;
    }
  }
  return len;
}

/*
 *
 */
void get_unique_chars(struct puzzle *puz) {
  unsigned int i, j, k, m, len;
  char ch;

  m = 0;
  for (i = 0; i < puz->num_words; i = i + 1) {
    puz->word_len[i] = strlen(puz->puzzle + puz->start[i]);
    if (m < puz->word_len[i])
      m = puz->word_len[i];
  }
  puz->num_unique = 0;
  for (j = 0; j < m; j = j + 1) {
    for (i = 0; i < puz->num_words; i = i + 1) {
      len = puz->word_len[i];
      if (j < len) {
        ch = puz->puzzle[puz->start[i] + len - 1 - j];
        k = 0;
        while (k < puz->num_unique && puz->unique_chars[k] != ch)
          k = k + 1;
        if (k == puz->num_unique) {
          if (puz->num_unique >= BASE)
            return;
          puz->unique_chars[puz->num_unique] = ch;
          puz->num_unique = puz->num_unique + 1;
        }
      }
    }
  }
}

/*
 *
 */
void index_words(struct puzzle *p) {
  unsigned int i, j, k;
  char ch;

  for (i = 0; i < p->num_words; i = i + 1) {
    for (j = 0; j < p->word_len[i]; j = j + 1) {
      ch = p->puzzle[p->start[i] + j];
      for (k = 0; k < p->num_unique; k = k + 1) {
        if (p->unique_chars[k] == ch)
          p->puzzle[p->start[i] + j] = k;
      }
    }
  }
}

/*
 * Verificacion recursiva columna a columna (como solvePuzzleHelper)
 */
int solve_puzzle_helper(struct puzzle *puz, unsigned int col,
                        unsigned int start, unsigned long last_sum,
                        unsigned char index) {
  unsigned long sum;
  unsigned int i, len, res_len, has_char;
  char res_char;
  unsigned char ch_idx;

  res_len = puz->word_len[puz->num_words - 1];
  sum = last_sum;
  while (1) {
    has_char = 0;
    for (i = start; i < puz->num_words - 1; i = i + 1) {
      len = puz->word_len[i];
      if (col < len) {
        has_char = 1;
        ch_idx = puz->puzzle[puz->start[i] + len - 1 - col];

        if (ch_idx >= index) {
          puz->last_col[index + 1] = col;
          puz->last_sum[index + 1] = sum;
          puz->last_word[index + 1] = i;
          return 1;
        }
        sum = sum + puz->assigned_digits[ch_idx];
      }
    }
    if (has_char == 0 && col >= res_len)
      return (sum == 0);
    if (col < res_len) {
      res_char = puz->puzzle[puz->start[puz->num_words - 1] + res_len - 1 - col];
      if (res_char >= index) {
        if (res_char == index) { // res_char esta forzado a (sum % BASE)
          puz->last_col[index + 1] = col;
          puz->last_sum[index + 1] = sum;
          puz->last_word[index + 1] = puz->num_words - 1;
          return (sum % BASE) + BASE;
        }
      }
      if (puz->assigned_digits[(int)res_char] != (sum % BASE))
        return 0;
    } else {
      if (sum % BASE != 0)
        return 0;
    }
    // return solve_puzzle_helper(puz, col + 1, 0, sum / BASE, index);
    col = col + 1;
    start = 0;
    sum = sum / BASE;
  }
}

/*
 *  Devuelve cuantas soluciones encontro (equivalente a assignDigits)
 */
unsigned long search(struct puzzle *puz, unsigned char index, int print) {
  unsigned long count;
  unsigned int i, d, s;

  nodes = nodes + 1;
  s = solve_puzzle_helper(puz, puz->last_col[index], puz->last_word[index],
                          puz->last_sum[index], index);
  if (s == 0) // esta asignacion no sirvio, se rechaza
    return 0;
  // Caso base: todas las letras tienen un digito asignado
  if (index == puz->num_unique) {
    // Es solucion
    if (print) {
      for (i = 0; i < puz->num_unique; i = i + 1) {
        printf("%c=%d ", puz->unique_chars[i], puz->assigned_digits[i]);
      }
      printf("\n");
    }
    return 1;
  }
  count = 0;
  if (s >= BASE) {
    d = s % BASE;
    if (!puz->used_digits[d]) {
      puz->assigned_digits[index] = d;
      puz->used_digits[d] = 1;
      count = count + search(puz, index + 1, print);
      puz->used_digits[d] = 0;
    }
    return count;
  }
  for (d = 0; d < BASE; d = d + 1) {
    if (!puz->used_digits[d]) {
      puz->assigned_digits[index] = d;
      puz->used_digits[d] = 1;
      count = count + search(puz, index + 1, print);
      puz->used_digits[d] = 0;
    }
  }
  return count;
}

/*
 *
 */
void bench(struct puzzle *puz, int print) {
  unsigned long count, nodes0;
  long t_start, t_end;
  float elapsed, sec, us;

  t_start = clock();
  count = search(puz, 0, 0);
  t_end = clock();
  elapsed = t_end - t_start;
  sec = elapsed / CLOCKS_PER_SEC;
  us = sec * 1000000.0;
  nodes0 = nodes;
  if (print)
    search(puz, 0, 1);
  printf("%lu solutions\n", count);
  printf("%f s (%.2f us)\n", sec, us);
  printf("Nodes visited: %lu\n", nodes0);
}

/*
 *
 */
int main(int argc, char *argv[]) {
  struct puzzle *puz;
  int print, n;
  long filesize;
  FILE *file;
  char *buf, *p, *q, *r;

  if (argc == 3) {
    file = fopen(argv[1], "r");
    if (!file)
      return 1;
    fseek(file, 0, SEEK_END);
    filesize = ftell(file);
    fseek(file, 0, SEEK_SET);
    buf = calloc(filesize + 1, 1);
    fread(buf, 1, filesize, file);
    fclose(file);
    p = buf;
    while (*p) { // inicio de la  linea actual del archivo
      q = p;
      while (*q != '\n' && *q != '\0')
        q = q + 1;
      if (*q == '\n') {
        *q = '\0';
        r = q + 1;
      } else
        r = q;
      nodes = 0;
      printf("\n%s\n", p);
      puz = calloc(1, sizeof(struct puzzle));
      puz->puzzle = p;
      n = count_words(p);
      if (n >= 2) {
        puz->start = calloc(n, sizeof(unsigned int));
        puz->word_len = calloc(n, sizeof(unsigned int));
        parse(p, p, puz->start);
        puz->num_words = n;
        get_unique_chars(puz);
        index_words(puz);
        print = strcmp(argv[2], "count") != 0;
        bench(puz, print);
        free(puz->start);
        free(puz->word_len);
      }
      free(puz);
      p = r;
    }
    free(buf);
  } else
    printf("Usage: %s <filename> <all, count>\n", argv[0]);
  return 0;
}
