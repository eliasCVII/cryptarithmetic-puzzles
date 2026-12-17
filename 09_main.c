/*****************************************************
 *
 * 09_main.c : Busqueda y verificacion iterativas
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
#define CONFLICT -1  // verify_columns: la asignacion parcial ya no tiene solucion
#define UNKNOWN BASE // verify_columns: sin contradiccion hasta ahora; 0..9 = digito forzado
#define NO_LETTER BASE // la palabra no tiene letra en esa columna

struct puzzle {
  char *text;                          // la suma; prepare_puzzle cambia cada letra por su indice
  unsigned int *start;                 // donde empieza cada palabra en text
  unsigned int *word_len;              // largo de cada palabra
  unsigned int num_words;              // sumandos + resultado
  unsigned int max_len;                // largo de la palabra mas larga = columnas
  unsigned char assigned_digits[BASE]; // digito de cada letra, por indice
  unsigned char used_digits[BASE];     // 1 si el digito ya lo tiene una letra
  char unique_chars[BASE];             // las letras distintas; su posicion es su indice
  unsigned char num_unique;            // cantidad de letras distintas
};

// Lo que guarda cada nivel de la busqueda iterativa
struct stack {
  unsigned int column[BASE + 1];      // columna donde quedo la revision
  unsigned int position[BASE + 1];    // palabra de esa columna donde quedo
  unsigned int sum[BASE + 1];         // suma parcial de esa columna, con acarreo
  unsigned char next_digit[BASE + 1]; // siguiente digito por probar
  unsigned char end[BASE + 1];        // se prueban los digitos menores que end
};

unsigned long nodes; // nodos visitados por la busqueda

// Bytes que reserva el programa para un puzle: struct, texto y arreglos por palabra.
unsigned long required_memory(struct puzzle *p, unsigned int len) {
  return sizeof(struct puzzle) + len + 1 + 2 * p->num_words * sizeof(unsigned int);
}

// Devuelve el indice (0-9) de la letra ch; si es nueva, la agrega a unique_chars.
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

// Separa la suma en palabras: guarda donde empieza cada una y su largo.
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

// Separa las palabras y cambia cada letra de text por su indice (0-9).
// Las letras se numeran por columna, desde las unidades, para que la
// busqueda asigne primero las letras de las columnas de la derecha.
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

// Indice de la letra de la palabra word en la columna column (contando
// desde las unidades), o NO_LETTER si la palabra es mas corta.
unsigned char get_char_index(struct puzzle *p, unsigned int column, unsigned int word) {
  if (column >= p->word_len[word]) {
    return NO_LETTER;
  }
  return p->text[p->start[word] + p->word_len[word] - column - 1];
}

// Revisa las columnas desde las unidades con las letras que ya tienen digito
// (las de indice menor que level) y se detiene en la primera letra sin digito.
// Devuelve CONFLICT si alguna columna ya no calza, y UNKNOWN si no hay contradiccion.
// Si la unica letra sin digito de la columna es la del resultado, su digito
// queda forzado y se devuelve (0-9).
// Retoma desde el punto que el nivel anterior guardo en stack y guarda en el
// nivel siguiente donde se detuvo, para no repetir trabajo.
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

// Misma busqueda que backtrack en 08, pero con un ciclo y una pila (stack)
// en vez de recursion. entering vale 1 al llegar a un nivel nuevo y 0 al
// volver de uno que ya probo todos sus digitos.
// Devuelve 1 al encontrar la primera solucion y 0 si no hay.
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

// Por cada linea del archivo: mide, lee, prepara, busca e imprime una fila
// del CSV con los tiempos, los nodos y la solucion.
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
  printf("version,linea,sumandos,largo,letras,encontrada,lectura_s,preparacion_s,busqueda_s,nodos,bytes_solicitados,asignacion\n");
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

    printf("09,%lu,%u,%u,%d,%d,", line, words - 1, longest, p->num_unique, found);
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
