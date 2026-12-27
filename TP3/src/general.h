#ifndef GENERAL_H
#define GENERAL_H
#include <stdbool.h>
#include <stddef.h>
/* En los archivos de cabecera (header files) (*.h) poner DECLARACIONES (evitar
 * DEFINICIONES) de C, así como directivas de preprocesador */
/* Recordar solamente indicar archivos *.h en las directivas de preprocesador
 * #include, nunca archivos *.c */

#define YYLTYPE YYLTYPE

typedef struct YYLTYPE {
  int first_line;
  int first_column;
  int last_line;
  int last_column;
} YYLTYPE;

#define INICIO_CONTEO_LINEA 1
#define INICIO_CONTEO_COLUMNA 1

typedef enum {
  variables,
  parametro,
  funciones,
  sentencias,
  invalidSyntax,
  noRecoconocidos
} tipo_lista;

typedef struct NodoVariables {  // van por orden de aparicion
  char* tipoDeDato;
  char* token;
  int linea;
  struct NodoVariables* sig;
} NodoVariables;

typedef struct NodoParametro {
  char* tipoDeDato;
  char* token;
  int linea;
  struct NodoParametro* sig;
} NodoParametro;

typedef struct NodoFunciones {  // van por orden de aparicion
  bool esDefinicion;
  char* nombre;  // nombre de la funcion encontrada
  char* tipoRetorno;
  int linea;
  NodoParametro* listaParametros;

  struct NodoFunciones* sig;
} NodoFunciones;

typedef struct NodoSentencias {
  char* tipoDeDato;
  char* token;  // aca va la sentencia encontrada
  int columna;
  int linea;
  struct NodoSentencias* sig;
} NodoSentencias;

typedef struct NodoInvalidSyntax {
  char* token;
  int linea;
  struct NodoInvalidSyntax* sig;
} NodoInvalidSyntax;

typedef struct NodoNoReconocidos {
  char* token;
  int linea;
  int columna;
  struct NodoNoReconocidos* sig;
} NodoNoReconocidos;

// aca preparo las listas para el general.c, se accede via los getters
// obtenerLista...

// contemplar lista vacia en agregar al final

// ej : float potencia(float base, long exp)
// debe leer:
// potencia: definicion, input: float base, long exp, retorna: float, linea 1

/*Definir (en un header común, ej. reporte.h) las estructuras de datos
(probablemente listas enlazadas, siguiendo el patrón de NodoToken del TP2)
para cada uno de los 5 listados: variables, funciones, sentencias, errores
sintácticos y cadenas no reconocidas. Consensuar esta interfaz con todos los
módulos de gramática antes de que empiecen a poblarlas, ya que todos van a hacer
agregar...() sobre estas listas desde sus acciones semánticas. Nota: aunque está
agrupada bajo la etiqueta reporte, conviene resolverla junto con la
infraestructura inicial (es la tarea número 6 de la secuencia), porque las
tareas 23, 25, 39, 43, 49 y 50 ya la necesitan lista.*/

void pausa(void);

void inicializarUbicacion(void);

void reinicializarUbicacion(void);

/* Utilidades de cadenas usadas para armar los tipos de dato (ej. "unsigned
 * int") sin depender de extensiones no estándar como strdup */
char* copiarCadena(const char* origen);

char* concatenarTipo(const char* prefijo, const char* base);

/* Listado 1: variables declaradas.
   declarador/lista_declaradores arman una cadena temporal de NodoVariables (con
   tipoDeDato en NULL, ya que el tipo es un hermano en la regla de
   declaracion_variable y todavía no se conoce al reducir cada declarador).
   registrarVariables() vuelca esa cadena temporal al listado real ya con el
   tipo completo. */
NodoVariables* crearNodoVariable(char* token, int linea);

NodoVariables* encadenarVariable(NodoVariables* lista, NodoVariables* nuevo);

void registrarVariables(char* tipoDeDato, NodoVariables* listaTemporal);

void agregarVariable(char* tipoDeDato, char* token, int linea);

NodoVariables* obtenerListaVariables(void);

/* Listado de parametros de una funcion (no es uno de los 5 listados del
 * reporte, cuelga de NodoFunciones) */
NodoParametro* crearNodoParametro(char* tipoDeDato, char* token, int linea);

NodoParametro* encadenarParametro(NodoParametro* lista, NodoParametro* nuevo);

/* Listado 2: funciones (declaradas -esDefinicion=false- y definidas
 * -esDefinicion=true-, comparten la misma lista) */
void agregarFuncion(bool esDefinicion, char* nombre, char* tipoRetorno,
                    NodoParametro* listaParametros, int linea);

NodoFunciones* obtenerListaFunciones(void);

/* Listado 3: sentencias (seleccion, iteracion, etiquetada, salto).
   Nota: por ser un parser bottom-up, una sentencia compuesta (ej. un "if" con
   un "while" adentro) se agrega DESPUES que las sentencias de su cuerpo, aunque
   aparezca antes en el archivo. Al imprimir este listado (tarea 51/52) hay que
   ordenar por (linea, columna) para respetar el orden de aparicion real. */
void agregarSentencia(char* tipoDeDato, int linea, int columna);

NodoSentencias* obtenerListaSentencias(void);

/* Listado 4: estructuras sintácticas no reconocidas (errores sintácticos) */

void agregarSintaxisInvalida(char* token, int linea);
NodoInvalidSyntax* obtenerListaInvalidSyntax(void);

/* Registrar ruta del archivo y recuperar la línea de código fallida */
void configurarRutaArchivo(const char* ruta);
char* obtenerLineaCodigo(int numeroLinea);

/* Listado 5: cadenas no reconocidas (errores léxicos) */
void agregarNoReconocido(char* token, int linea, int columna);

NodoNoReconocidos* obtenerListaNoReconocidos(void);

void generarReporteFinal(void);

void imprimirListadoVariables(void);
void imprimirListadoFunciones(void);
void imprimirListadoSentencias(void);
void imprimirListadoInvalidSyntax(void);
void imprimirListadoNoReconocidos(void);

void liberarMemoria(void);

#endif

