/*****************************************************
 *
 * medir_memoria.c : Corre un programa y escribe la memoria maxima que uso
 *
 * Programmers: E. Contreras V. y N. Diaz G.
 *
 ****************************************************/

#include <stdio.h>
#include <unistd.h>
#include <sys/wait.h>
#include <sys/resource.h>

// Corre argv[1] con sus argumentos, escribe en stderr "maxrss_kb N" (la memoria maxima que uso,
// en kB en Linux) y termina con el mismo codigo de salida que el programa (1 si lo detuvo una senal).
int main(int argc, char *argv[]) {
  struct rusage usage;
  int status, pid;

  if (argc < 2) {
    printf("Uso: %s programa argumentos...\n", argv[0]);
    return 1;
  }
  pid = fork();
  if (pid == 0) {
    execvp(argv[1], argv + 1);
    return 127;
  }
  waitpid(pid, &status, 0);
  getrusage(RUSAGE_CHILDREN, &usage);
  fprintf(stderr, "maxrss_kb %ld\n", usage.ru_maxrss);
  if (WIFEXITED(status)) {
    return WEXITSTATUS(status);
  }
  return 1;
}
