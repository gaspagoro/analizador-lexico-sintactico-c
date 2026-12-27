/* En los archivos (*.c) se pueden poner tanto DECLARACIONES como DEFINICIONES
 * de C, así como directivas de preprocesador */
/* Recordar solamente indicar archivos *.h en las directivas de preprocesador
 * #include, nunca archivos *.c */

#include "general.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern YYLTYPE yylloc;

void pausa(void) {
  printf("Presione ENTER para continuar...\n");
  getchar();
}

void inicializarUbicacion(void) {
  yylloc.first_line = yylloc.last_line = INICIO_CONTEO_LINEA;
  yylloc.first_column = yylloc.last_column = INICIO_CONTEO_COLUMNA;
}

void reinicializarUbicacion(void) {
  yylloc.first_line = yylloc.last_line;
  yylloc.first_column = yylloc.last_column;
}

char* copiarCadena(const char* origen) {
  char* copia = malloc(strlen(origen) + 1);
  strcpy(copia, origen);
  return copia;
}

char* concatenarTipo(const char* prefijo, const char* base) {
  char* resultado =
      malloc(strlen(prefijo) + strlen(base) + 2);  // +1 espacio, +1 '\0'
  strcpy(resultado, prefijo);
  strcat(resultado, " ");
  strcat(resultado, base);
  return resultado;
}

// ---------- Listado 1: variables ----------

static NodoVariables *listaVariablesInicio = NULL, *listaVariablesFin = NULL;

NodoVariables* crearNodoVariable(char* token, int linea) {
  NodoVariables* nodo = malloc(sizeof(NodoVariables));
  nodo->tipoDeDato = NULL;  // se completa recien en registrarVariables(),
                            // cuando se conoce el tipo
  nodo->token = token;
  nodo->linea = linea;
  nodo->sig = NULL;
  return nodo;
}

NodoVariables* encadenarVariable(NodoVariables* lista, NodoVariables* nuevo) {
  if (lista == NULL) return nuevo;
  NodoVariables* actual = lista;
  while (actual->sig != NULL) actual = actual->sig;
  actual->sig = nuevo;
  return lista;
}

void agregarVariable(char* tipoDeDato, char* token, int linea) {
  NodoVariables* nodo = malloc(sizeof(NodoVariables));
  nodo->tipoDeDato = tipoDeDato;
  nodo->token = token;
  nodo->linea = linea;
  nodo->sig = NULL;
  if (listaVariablesFin == NULL) {
    listaVariablesInicio = listaVariablesFin = nodo;
  } else {
    listaVariablesFin->sig = nodo;
    listaVariablesFin = nodo;
  }
}

void registrarVariables(char* tipoDeDato, NodoVariables* listaTemporal) {
  NodoVariables* actual = listaTemporal;
  while (actual != NULL) {
    NodoVariables* siguiente = actual->sig;
    agregarVariable(copiarCadena(tipoDeDato), actual->token, actual->linea);
    free(actual);  // cada declarador tiene su propia copia del tipo; este nodo
                   // temporal ya no hace falta
    actual = siguiente;
  }
  free(tipoDeDato);
}

NodoVariables* obtenerListaVariables(void) { return listaVariablesInicio; }

void imprimirListadoVariables(void) {
  NodoVariables* act = obtenerListaVariables();
  printf(
      "* Listado de variables declaradas (tipo de dato y numero de linea):\n");
  if (act == NULL) {
    printf("-\n");
  } else {
    while (act != NULL) {
      printf("%s: %s, linea %d\n", act->token, act->tipoDeDato, act->linea);
      act = act->sig;
    }
  }
  printf("\n");
}

// ---------- Parametros (cuelgan de un NodoFunciones, no son un listado del
// reporte en si) ----------

NodoParametro* crearNodoParametro(char* tipoDeDato, char* token, int linea) {
  NodoParametro* nodo = malloc(sizeof(NodoParametro));
  nodo->tipoDeDato = tipoDeDato;
  nodo->token = token;
  nodo->linea = linea;
  nodo->sig = NULL;
  return nodo;
}

NodoParametro* encadenarParametro(NodoParametro* lista, NodoParametro* nuevo) {
  if (lista == NULL) return nuevo;
  NodoParametro* actual = lista;
  while (actual->sig != NULL) actual = actual->sig;
  actual->sig = nuevo;
  return lista;
}

// ---------- Listado 2: funciones (declaradas y definidas) ----------

static NodoFunciones *listaFuncionesInicio = NULL, *listaFuncionesFin = NULL;

void agregarFuncion(bool esDefinicion, char* nombre, char* tipoRetorno,
                    NodoParametro* listaParametros, int linea) {
  NodoFunciones* nodo = malloc(sizeof(NodoFunciones));
  nodo->esDefinicion = esDefinicion;
  nodo->nombre = nombre;
  nodo->tipoRetorno = tipoRetorno;
  nodo->linea = linea;
  nodo->listaParametros = listaParametros;
  nodo->sig = NULL;
  if (listaFuncionesFin == NULL) {
    listaFuncionesInicio = listaFuncionesFin = nodo;
  } else {
    listaFuncionesFin->sig = nodo;
    listaFuncionesFin = nodo;
  }
}

NodoFunciones* obtenerListaFunciones(void) { return listaFuncionesInicio; }

void imprimirListadoFunciones(void) {
  NodoFunciones* act = obtenerListaFunciones();
  printf("* Listado de funciones declaradas o definidas:\n");
  if (act == NULL) {
    printf("-\n");
  } else {
    while (act != NULL) {
      printf("%s: %s, input: ", act->nombre,
             act->esDefinicion ? "definicion" : "declaracion");

      if (act->listaParametros == NULL) {
        printf("void");
      } else {
        NodoParametro* p = act->listaParametros;
        while (p != NULL) {
          printf("%s %s", p->tipoDeDato, p->token);
          if (p->sig != NULL) {
            printf(", ");
          }
          p = p->sig;
        }
      }
      printf(", retorna: %s, linea %d\n", act->tipoRetorno, act->linea);
      act = act->sig;
    }
  }
  printf("\n");
}

// ---------- Listado 3: sentencias ----------

static NodoSentencias *listaSentenciasInicio = NULL, *listaSentenciasFin = NULL;

void agregarSentencia(char* tipoDeDato, int linea, int columna) {
  NodoSentencias* nodo = malloc(sizeof(NodoSentencias));
  nodo->tipoDeDato = tipoDeDato;
  nodo->token = tipoDeDato;
  nodo->linea = linea;
  nodo->columna = columna;
  nodo->sig = NULL;
  if (listaSentenciasFin == NULL) {
    listaSentenciasInicio = listaSentenciasFin = nodo;
  } else {
    listaSentenciasFin->sig = nodo;
    listaSentenciasFin = nodo;
  }
}

NodoSentencias* obtenerListaSentencias(void) { return listaSentenciasInicio; }

void ImprimirSentencias() {
  printf("* Listado de sentencias indicando tipo, numero de linea y de columna:\n");

  int cantidad = 0;
  for (NodoSentencias* s = obtenerListaSentencias(); s != NULL; s = s->sig) cantidad++;

  if (cantidad == 0) {
    printf("-\n");
    printf("\n");
    return;
  }

  // Un parser bottom-up agrega las sentencias compuestas (if/while/for/...) despues que las
  // de su cuerpo, aunque aparezcan primero en el archivo; hay que ordenar por (linea, columna)
  // para respetar el orden de aparicion real antes de imprimir.
  NodoSentencias** ordenadas = malloc(sizeof(NodoSentencias*) * cantidad);
  int i = 0;
  for (NodoSentencias* s = obtenerListaSentencias(); s != NULL; s = s->sig) ordenadas[i++] = s;

  for (int a = 0; a < cantidad; a++)
    for (int b = a + 1; b < cantidad; b++)
      if (ordenadas[b]->linea < ordenadas[a]->linea ||
          (ordenadas[b]->linea == ordenadas[a]->linea && ordenadas[b]->columna < ordenadas[a]->columna)) {
        NodoSentencias* tmp = ordenadas[a];
        ordenadas[a] = ordenadas[b];
        ordenadas[b] = tmp;
      }

  for (int k = 0; k < cantidad; k++)
    printf("%s: linea %d, columna %d\n", ordenadas[k]->token, ordenadas[k]->linea, ordenadas[k]->columna);
  free(ordenadas);

  printf("\n");
}

// ---------- Listado 4: estructuras sintácticas no reconocidas ----------
// aca preparo las listas para el misFunciones.c

static NodoInvalidSyntax *listaInvalidSyntaxInicio = NULL,
                         *listaInvalidSyntaxFin = NULL;
static char rutaArchivoEntrada[512] = "";

void configurarRutaArchivo(const char* ruta) {
  strncpy(rutaArchivoEntrada, ruta, sizeof(rutaArchivoEntrada) - 1);
}

char* obtenerLineaCodigo(int numeroLinea) {
  if (rutaArchivoEntrada[0] == '\0') return copiarCadena("error");

  FILE* f = fopen(rutaArchivoEntrada, "r");
  if (!f) return copiarCadena("error");

  char buffer[512] = "";
  int lineaActual = 1;
  while (fgets(buffer, sizeof(buffer), f)) {
    if (lineaActual == numeroLinea) {
      size_t len = strlen(buffer);
      while (len > 0 && (buffer[len - 1] == '\n' || buffer[len - 1] == '\r')) {
        buffer[len - 1] = '\0';
        len--;
      }

      char* inicio = buffer;
      while (*inicio == ' ' || *inicio == '\t') {
        inicio++;
      }
      fclose(f);
      return copiarCadena(inicio);
    }
    lineaActual++;
  }
  fclose(f);
  return copiarCadena("error");
}

void agregarSintaxisInvalida(char* token, int linea) {
  NodoInvalidSyntax* nodo = malloc(sizeof(NodoInvalidSyntax));
  nodo->token = token;
  nodo->linea = linea;
  nodo->sig = NULL;

  if (listaInvalidSyntaxFin == NULL) {
    listaInvalidSyntaxInicio = listaInvalidSyntaxFin = nodo;
  } else {
    listaInvalidSyntaxFin->sig = nodo;
    listaInvalidSyntaxFin = nodo;
  }
}

NodoInvalidSyntax* obtenerListaInvalidSyntax(void) {
  return listaInvalidSyntaxInicio;
}

void imprimirListadoInvalidSyntax(void) {
  NodoInvalidSyntax* act = obtenerListaInvalidSyntax();
  printf("* Listado de estructuras sintacticas no reconocidas:\n");
  if (act == NULL) {
    printf("-\n");
  } else {
    while (act != NULL) {
      printf("\"%s\": linea %d\n", act->token, act->linea);
      act = act->sig;
    }
  }
  printf("\n");
}

// ---------- Listado 5: cadenas no reconocidas ----------

static NodoNoReconocidos *listaNoReconocidosInicio = NULL,
                         *listaNoReconocidosFin = NULL;

void agregarNoReconocido(char* token, int linea, int columna) {
  NodoNoReconocidos* nodo = malloc(sizeof(NodoNoReconocidos));
  nodo->token = token;
  nodo->linea = linea;
  nodo->columna = columna;
  nodo->sig = NULL;

  if (listaNoReconocidosFin == NULL) {
    listaNoReconocidosInicio = listaNoReconocidosFin = nodo;
  } else {
    listaNoReconocidosFin->sig = nodo;
    listaNoReconocidosFin = nodo;
  }
}

NodoNoReconocidos* obtenerListaNoReconocidos(void) {
  return listaNoReconocidosInicio;
}

void imprimirListadoNoReconocidos(void) {
  NodoNoReconocidos* act = obtenerListaNoReconocidos();
  printf("* Listado de cadenas no reconocidas:\n");
  if (act == NULL) {
    printf("-\n");
  } else {
    while (act != NULL) {
      printf("%s: linea %d, columna %d\n", act->token, act->linea,
             act->columna);
      act = act->sig;
    }
  }
  printf("\n");
}

// generarReporteFinal

void generarReporteFinal(void) {
  imprimirListadoVariables();
  imprimirListadoFunciones();
  ImprimirSentencias();
  imprimirListadoInvalidSyntax();
  imprimirListadoNoReconocidos();
}

/* LIBERAR MEMORIA */

void liberarMemoria(void) {
  // Liberar variables
  NodoVariables* v = listaVariablesInicio;
  while (v != NULL) {
    NodoVariables* sig = v->sig;
    free(v->token);
    free(v->tipoDeDato);
    free(v);
    v = sig;
  }

  listaVariablesInicio = listaVariablesFin = NULL;

  // Liberar funciones y parametros
  NodoFunciones* f = listaFuncionesInicio;
  while (f != NULL) {
    NodoFunciones* sigF = f->sig;
    free(f->nombre);
    free(f->tipoRetorno);

    NodoParametro* p = f->listaParametros;
    while (p != NULL) {
      NodoParametro* sigP = p->sig;
      free(p->token);
      free(p->tipoDeDato);
      free(p);
      p = sigP;
    }

    free(f);
    f = sigF;
  }

  listaFuncionesInicio = listaFuncionesFin = NULL;

  // Liberar sentencias
  NodoSentencias* s = listaSentenciasInicio;
  while (s != NULL) {
    NodoSentencias* sigS = s->sig;
    free(s->tipoDeDato);
    // no hacer free(s->token) porque es el mismo puntero que tipoDeDato
    free(s);
    s = sigS;
  }
  listaSentenciasInicio = listaSentenciasFin = NULL;

  // Liberar invalidSyntax
  NodoInvalidSyntax* i = listaInvalidSyntaxInicio;
  while (i != NULL) {
    NodoInvalidSyntax* sigI = i->sig;
    free(i->token);
    free(i);
    i = sigI;
  }
  listaInvalidSyntaxInicio = listaInvalidSyntaxFin = NULL;

  // Liberar cadenas no reconocidas
  NodoNoReconocidos* nr = listaNoReconocidosInicio;
  while (nr != NULL) {
    NodoNoReconocidos* sig = nr->sig;
    free(nr->token);
    free(nr);
    nr = sig;
  }
  listaNoReconocidosInicio = listaNoReconocidosFin = NULL;
}

