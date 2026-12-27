// Reconoce las constantes enteras de C

#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
// #include "definiciones.h"

#define CANT_ESTADOS 7
#define CANT_COLUMNAS 6

// Definición de los estados del AFD
typedef enum e_Estado { Q0, Q1, Q2, Q3, Q4, Q5, Q6 } e_Estado;

typedef enum e_Columna { A, B, C, D, E, Otro } e_Columna;

#define ESTADO_INICIAL Q0
#define ESTADO_FINAL_DECIMAL Q2
#define ESTADO_FINAL_OCTAL_1 Q1
#define ESTADO_FINAL_OCTAL_2 Q5
#define ESTADO_FINAL_HEXADECIMAL Q4
#define CENTINELA ','

// A := 0
// B := [1-7]
// C := [8-9]
// D := [a-fA-F]
// E := [xX]

// Definición de la tabla de transiciones
e_Estado tabla_transiciones[CANT_ESTADOS][CANT_COLUMNAS] = {
    /*   A   */ /*  B  */ /*  C  */ /*  D  */ /*  E  */ /* Otro */
    /* Q0- */ {Q1, Q2, Q2, Q6, Q6, Q6},
    /* Q1+ */ {Q5, Q5, Q6, Q6, Q3, Q6},
    /* Q2+ */ {Q2, Q2, Q2, Q6, Q6, Q6},
    /* Q3  */ {Q4, Q4, Q4, Q4, Q6, Q6},
    /* Q4+ */ {Q4, Q4, Q4, Q4, Q6, Q6},
    /* Q5+ */ {Q5, Q5, Q6, Q6, Q6, Q6},
    /* Q6  */ {Q6, Q6, Q6, Q6, Q6, Q6}};

e_Columna caracter_a_columna(int c) {
  switch (c) {
    case '0':
      return A;

    case '1':
    case '2':
    case '3':
    case '4':
    case '5':
    case '6':
    case '7':
      return B;

    case '8':
    case '9':
      return C;

    case 'a':
    case 'b':
    case 'c':
    case 'd':
    case 'e':
    case 'f':
    case 'A':
    case 'B':
    case 'C':
    case 'D':
    case 'E':
    case 'F':
      return D;

    case 'x':
    case 'X':
      return E;

    default:
      return Otro;
  }
}

void fin_de_cadena(e_Estado estado, FILE *output) {
  switch (estado) {
    case ESTADO_FINAL_DECIMAL:
      fprintf(output, " DECIMAL\n");
      return;
    case ESTADO_FINAL_OCTAL_1:
    case ESTADO_FINAL_OCTAL_2:
      fprintf(output, " OCTAL\n");
      return;
    case ESTADO_FINAL_HEXADECIMAL:
      fprintf(output, " HEXADECIMAL\n");
      return;
    default:
      fprintf(output, " NO RECONOCIDA\n");
  }
}

// Lee caracter a caracter y aplica la funcion de transición hasta encontrar un
// centinela o EOF, después empieza de nuevo con el siguiente lexema
void scanner(FILE *entrada, FILE *salida) {
  int c;
  e_Estado estado_actual = ESTADO_INICIAL;
  while ((c = fgetc(entrada)) != EOF) {
    if (c != CENTINELA) {
      fputc(c, salida);
      estado_actual = tabla_transiciones[estado_actual][caracter_a_columna(c)];
    } else {
      fin_de_cadena(estado_actual, salida);
      estado_actual = ESTADO_INICIAL;
    }
  }
  fin_de_cadena(estado_actual, salida);
}

int main(int argc, char *argv[]) {
  if (argc < 2) {
    printf("Uso: %s <ARCHIVO_ENTRADA> [...]\n", argv[0]);
    return EXIT_FAILURE;
  }

  FILE *entrada = fopen(argv[1], "r");
  if (entrada == NULL) {
    printf("%s: Error al intentar abrir el archivo: %s\n", argv[1],
           strerror(errno));
    return EXIT_FAILURE;
  }

  FILE *salida = (argc >= 3) ? fopen(argv[2], "w") : stdout;
  if (salida == NULL) {
    salida = stdout;
  }

  scanner(entrada, salida);

  fclose(entrada);
  if (salida != stdout) fclose(salida);
  return EXIT_SUCCESS;
}
