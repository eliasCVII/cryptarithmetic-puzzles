/*****************************************************
 *
 * 11_main.c : Tabla de conteos por columna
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
#define CONFLICT -1    // verify_columns: la asignacion parcial ya no tiene solucion
#define UNKNOWN BASE   // verify_columns: sin contradiccion hasta ahora; 0..9 = digito forzado
#define NO_LETTER BASE // el resultado no tiene letra en esa columna

// En vez de guardar todas las letras (matriz de 10), cada columna guarda cuantas
// veces aparece cada letra entre los sumandos. La suma de una columna se calcula
// con a lo mas BASE multiplicaciones, sin importar cuantos sumandos tenga el puzle.
struct puzzle {
  unsigned long *count;                // count[column * BASE + letter]: veces que la letra aparece en los sumandos de esa columna
  unsigned char *span;                 // span[column]: 1 + mayor indice de letra de sumando en la columna; 0 si no tiene
  unsigned char *result;               // result[column]: letra del resultado en la columna, o NO_LETTER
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
  unsigned long carry[BASE + 1];      // acarreo que llega a esa columna
  unsigned char next_digit[BASE + 1]; // siguiente digito por probar
  unsigned char end[BASE + 1];        // se prueban los digitos menores que end
};

unsigned long nodes; // nodos visitados por la busqueda

// Bytes que reserva el programa para un puzle: struct, texto y tablas por columna.
unsigned long required_memory(struct puzzle *p, unsigned int len) {
  return sizeof(struct puzzle) + len + 1 + p->max_len * (BASE * sizeof(unsigned long) + 2);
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

// Llena las tablas recorriendo el texto una vez por columna, desde las unidades.
// En cada columna visita las palabras en orden (el resultado al final), igual
// que la matriz de 10; asi las letras quedan numeradas igual y la busqueda
// recorre el mismo arbol.
void prepare_puzzle(struct puzzle *p, char *text) {
  unsigned int i, column, start, word, len, last_word;
  unsigned char letter;

  len = strlen(text);
  last_word = p->num_words - 1;
  for (column = 0; column < p->max_len; column = column + 1) {
    p->result[column] = NO_LETTER;
    start = 0;
    word = 0;
    for (i = 0; i <= len; i = i + 1) {
      if (text[i] == '+' || text[i] == '=' || text[i] == '\0') {
        if (column < i - start) {
          letter = register_char(p, text[i - column - 1]);
          if (word == last_word) {
            p->result[column] = letter;
          } else {
            p->count[column * BASE + letter] = p->count[column * BASE + letter] + 1;
            if (letter + 1 > p->span[column]) {
              p->span[column] = letter + 1;
            }
          }
        }
        word = word + 1;
        start = i + 1;
      }
    }
  }
}

// Suma de los sumandos en una columna: cada letra por su digito y por las
// veces que aparece. Todas las letras de la columna deben tener digito.
unsigned long column_sum(struct puzzle *p, unsigned int column) {
  unsigned long sum;
  unsigned char letter;

  sum = 0;
  for (letter = 0; letter < p->span[column]; letter = letter + 1) {
    sum = sum + p->count[column * BASE + letter] * p->assigned_digits[letter];
  }
  return sum;
}

// Revisa las columnas desde las unidades con las letras que ya tienen digito
// (las de indice menor que level) y se detiene en la primera columna con un
// sumando sin digito. Devuelve CONFLICT si alguna columna ya no calza, y
// UNKNOWN si no hay contradiccion. Si la unica letra sin digito de la columna
// es la del resultado, su digito queda forzado y se devuelve (0-9).
// Retoma desde la columna y el acarreo que el nivel anterior guardo en stack,
// y guarda en el nivel siguiente donde se detuvo.
int verify_columns(struct puzzle *p, struct stack *stack, unsigned char level) {
  unsigned int column;
  unsigned long carry, sum;
  unsigned char letter;

  column = stack->column[level];
  carry = stack->carry[level];
  while (column < p->max_len) {
    if (p->span[column] > level) {
      stack->column[level + 1] = column;
      stack->carry[level + 1] = carry;
      return UNKNOWN;
    }
    sum = carry + column_sum(p, column);
    letter = p->result[column];
    if (letter == NO_LETTER) {
      if (sum % BASE != 0) {
        return CONFLICT;
      }
    } else {
      if (letter >= level) {
        stack->column[level + 1] = column;
        stack->carry[level + 1] = carry;
        return sum % BASE;
      }
      if (p->assigned_digits[letter] != sum % BASE) {
        return CONFLICT;
      }
    }
    carry = sum / BASE;
    column = column + 1;
  }
  if (carry != 0) {
    return CONFLICT;
  }
  return UNKNOWN;
}

// Misma busqueda iterativa que 10: un ciclo y una pila (stack) en vez de
// recursion. entering vale 1 al llegar a un nivel nuevo y 0 al volver de uno
// que ya probo todos sus digitos.
// Devuelve 1 al encontrar la primera solucion y 0 si no hay.
int solve_puzzle(struct puzzle *p) {
  struct stack stack;
  unsigned char level, d;
  int entering, check;

  level = 0;
  stack.column[0] = 0;
  stack.carry[0] = 0;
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

    p->count = calloc(longest * BASE, sizeof(unsigned long));
    p->span = calloc(longest, sizeof(unsigned char));
    p->result = calloc(longest, sizeof(unsigned char));
    prepare_puzzle(p, text);
    free(text);
    ready = clock();

    nodes = 0;
    found = solve_puzzle(p);
    end = clock();

    printf("11,%lu,%u,%u,%d,%d,", line, words - 1, longest, p->num_unique, found);
    print_time(read_time - start);
    print_time(ready - read_time);
    print_time(end - ready);
    printf("%lu,%lu,", nodes, bytes);
    print_solution(p->unique_chars, p->assigned_digits, p->num_unique, found);

    free(p->count);
    free(p->span);
    free(p->result);
    free(p);
  }
  fclose(file);
  return 0;
}
