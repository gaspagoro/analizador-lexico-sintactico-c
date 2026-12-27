/* Inicio de la seccion de prólogo (declaraciones y definiciones de C y directivas del preprocesador) */
%{
#include <stdio.h>
#include <math.h>
#include <errno.h>
#include "general.h"

	/* Declaración de la funcion yylex del analizador léxico, necesaria para que la funcion yyparse del analizador sintáctico pueda invocarla cada vez que solicite un nuevo token */
extern int yylex(void);
	/* Declaracion de la función yyerror para reportar errores, necesaria para que la función yyparse del analizador sintáctico pueda invocarla para reportar un error */
void yyerror(const char*);
%}
/* Fin de la sección de prólogo (declaraciones y definiciones de C y directivas del preprocesador) */

/* Inicio de la sección de declaraciones de Bison */

	/* Para requerir una versión mínima de Bison para procesar la gramática */
/* %require "2.4.1" */

	/* Para requirle a Bison que describa más detalladamente los mensajes de error al invocar a yyerror */
%define parse.error verbose
	/* Nota: esta directiva (escrita de esta manera) quedó obsoleta a partir de Bison v3.0, siendo reemplazada por la directiva: %define parse.error verbose */

	/* Para activar el seguimiento de las ubicaciones de los tokens (número de linea, número de columna) */
%locations

	/* Para especificar la colección completa de posibles tipos de datos para los valores semánticos */
%union {
        char* cadena;
        long entero;
        double real;
        char caracter;
        NodoVariables* nodoVariable;
        NodoParametro* nodoParametro;
}

        /* */
%token <cadena> IDENTIFICADOR
%token <entero> CONSTANTE_ENTERA
%token <real> CONSTANTE_REAL
%token <caracter> CONSTANTE_CARACTER
%token <cadena> CADENA
%token MAS_MAS MENOS_MENOS
%token MENOR_IGUAL MAYOR_IGUAL
%token IGUAL_IGUAL DISTINTO
%token AND OR
%token MAS_IGUAL MENOS_IGUAL MULTIPLICACION_IGUAL DIVISION_IGUAL
%token IF ELSE SWITCH
%token WHILE DO FOR
%token CASE DEFAULT CONTINUE BREAK RETURN
%token VOID
%token CHAR INT FLOAT DOUBLE
%token SHORT LONG SIGNED UNSIGNED
%token BOOL

%type <cadena> especificador_tipo_not_unsigned especificador_tipo_unsigned tipo_retorno
%type <nodoParametro> parametro lista_parametros
%type <nodoVariable> declarador lista_declaradores lista_declaradores_extra

	/* Para especificar el no-terminal de inicio de la gramática (el axioma). Si esto se omitiera, se asumiría que es el no-terminal de la primera regla */
%start unidad_traduccion

/* Fin de la sección de declaraciones de Bison */

/* Inicio de la sección de reglas gramaticales */
%%

input
        : %empty /* intencionalmente se deja el resto de esta línea vacía: es la producción nula */
        | input line
        ;

line
        : '\n'
        | expresiones_asignacion '\n'
        | declaracion_variable '\n'
        ;


// DEFINICIONES EXTERNAS
unidad_traduccion
        : %empty /* intencionalmente vacío: permite procesar un archivo sin código o EOF directo */
        | unidad_traduccion definicion_externa
        ;

/* declaracion_variable (global) y declaracion_prototipo_funcion/definicion_funcion NO pueden ser alternativas
   separadas de definicion_externa: todas arrancan con el mismo especificador de tipo + IDENTIFICADOR, y bison
   (LALR(1)) necesitaria 2 tokens de lookahead para decidir entre ellas (recien el token DESPUES del IDENTIFICADOR,
   '(' vs ';'/','/'=', distingue funcion de variable). Por eso se combinan en una sola regla que consume
   "tipo IDENTIFICADOR" una unica vez y recién ahí bifurca. VOID se deja aparte porque nunca puede ser variable. */
definicion_externa
        : tipo_retorno IDENTIFICADOR inicializador_opcional lista_declaradores_extra ';'
                { registrarVariables($1, encadenarVariable(crearNodoVariable($2, @2.first_line), $4)); }
        | tipo_retorno IDENTIFICADOR '(' ')' ';'
                { agregarFuncion(false, $2, $1, NULL, @1.first_line); }
        | tipo_retorno IDENTIFICADOR '(' VOID ')' ';'
                { agregarFuncion(false, $2, $1, NULL, @1.first_line); }
        | tipo_retorno IDENTIFICADOR '(' lista_parametros ')' ';'
                { agregarFuncion(false, $2, $1, $4, @1.first_line); }
        | tipo_retorno IDENTIFICADOR '(' ')' sentencia_compuesta
                { agregarFuncion(true, $2, $1, NULL, @1.first_line); }
        | tipo_retorno IDENTIFICADOR '(' VOID ')' sentencia_compuesta
                { agregarFuncion(true, $2, $1, NULL, @1.first_line); }
        | tipo_retorno IDENTIFICADOR '(' lista_parametros ')' sentencia_compuesta
                { agregarFuncion(true, $2, $1, $4, @1.first_line); }
        | VOID IDENTIFICADOR '(' ')' ';'
                { agregarFuncion(false, $2, copiarCadena("void"), NULL, @1.first_line); }
        | VOID IDENTIFICADOR '(' VOID ')' ';'
                { agregarFuncion(false, $2, copiarCadena("void"), NULL, @1.first_line); }
        | VOID IDENTIFICADOR '(' lista_parametros ')' ';'
                { agregarFuncion(false, $2, copiarCadena("void"), $4, @1.first_line); }
        | VOID IDENTIFICADOR '(' ')' sentencia_compuesta
                { agregarFuncion(true, $2, copiarCadena("void"), NULL, @1.first_line); }
        | VOID IDENTIFICADOR '(' VOID ')' sentencia_compuesta
                { agregarFuncion(true, $2, copiarCadena("void"), NULL, @1.first_line); }
        | VOID IDENTIFICADOR '(' lista_parametros ')' sentencia_compuesta
                { agregarFuncion(true, $2, copiarCadena("void"), $4, @1.first_line); }
        | error ';'
                { yyerrok; }
        ;

/* Cubre el '= expresion' opcional del PRIMER declarador de una declaracion_variable global. Los declaradores
   siguientes (si hay mas de uno) ya tienen su propio '=' opcional resuelto en la regla declarador. */
inicializador_opcional
        : %empty
        | '=' expresiones_asignacion
        ;

/* Los declaradores adicionales (' , declarador ...') de una declaracion_variable global, ya con el primer
   IDENTIFICADOR consumido aparte en definicion_externa (ver comentario de arriba). */
lista_declaradores_extra
        : %empty                                    { $$ = NULL; }
        | lista_declaradores_extra ',' declarador   { $$ = encadenarVariable($1, $3); }
        ;

// EXPRESIONES
expresiones_primarias
        : IDENTIFICADOR
        | CONSTANTE_ENTERA
        | CONSTANTE_REAL
        | CONSTANTE_CARACTER
        | CADENA
        | '(' expresiones_asignacion ')'
        ;

expresiones_postfijas
        : expresiones_primarias
        | expresiones_postfijas '(' ')'
        | expresiones_postfijas '(' lista_argumentos ')'
        | expresiones_postfijas MAS_MAS
        | expresiones_postfijas MENOS_MENOS
        ;

lista_argumentos
        : expresiones_asignacion
        | lista_argumentos ',' expresiones_asignacion
        ;

/* Sin VOID a proposito: VOID solo puede aparecer en definicion_externa como parte de una funcion, nunca de una
   variable, asi que se maneja aparte ahi (ver comentario en definicion_externa) para no reintroducir la ambiguedad. */
tipo_retorno
        : especificador_tipo_not_unsigned       { $$ = $1; }
        | especificador_tipo_unsigned           { $$ = $1; }
        | SIGNED especificador_tipo_unsigned    { $$ = concatenarTipo("signed", $2); }
        | UNSIGNED especificador_tipo_unsigned  { $$ = concatenarTipo("unsigned", $2); }
        ;

parametro
        : especificador_tipo_not_unsigned IDENTIFICADOR
                { $$ = crearNodoParametro($1, $2, @2.first_line); }
        | especificador_tipo_unsigned IDENTIFICADOR
                { $$ = crearNodoParametro($1, $2, @2.first_line); }
        | SIGNED especificador_tipo_unsigned IDENTIFICADOR
                { $$ = crearNodoParametro(concatenarTipo("signed", $2), $3, @3.first_line); }
        | UNSIGNED especificador_tipo_unsigned IDENTIFICADOR
                { $$ = crearNodoParametro(concatenarTipo("unsigned", $2), $3, @3.first_line); }
        ;

lista_parametros
        : parametro                        { $$ = $1; }
        | lista_parametros ',' parametro   { $$ = encadenarParametro($1, $3); }
        ;

expresiones_unarias
        : expresiones_postfijas
        | MAS_MAS expresiones_unarias
        | MENOS_MENOS expresiones_unarias
        ;

expresiones_multiplicativas
        : expresiones_unarias
        | expresiones_multiplicativas '*' expresiones_unarias
        | expresiones_multiplicativas '/' expresiones_unarias
        ;

expresiones_aditivas
        : expresiones_multiplicativas
        | expresiones_aditivas '+' expresiones_multiplicativas
        | expresiones_aditivas '-' expresiones_multiplicativas
        ;

expresiones_relacionales
        : expresiones_aditivas
        | expresiones_relacionales '<' expresiones_aditivas
        | expresiones_relacionales '>' expresiones_aditivas
        | expresiones_relacionales MENOR_IGUAL expresiones_aditivas
        | expresiones_relacionales MAYOR_IGUAL expresiones_aditivas
        ;

expresiones_igualdad
        : expresiones_relacionales
        | expresiones_igualdad IGUAL_IGUAL expresiones_relacionales
        | expresiones_igualdad DISTINTO expresiones_relacionales
        ;

expresiones_logicas_AND
        : expresiones_igualdad
        | expresiones_logicas_AND AND expresiones_igualdad
        ;

expresiones_logicas_OR
        : expresiones_logicas_AND
        | expresiones_logicas_OR OR expresiones_logicas_AND
        ;

expresiones_asignacion
        : expresiones_logicas_OR
        | expresiones_unarias '=' expresiones_asignacion
        | expresiones_unarias MAS_IGUAL expresiones_asignacion
        | expresiones_unarias MENOS_IGUAL expresiones_asignacion
        | expresiones_unarias MULTIPLICACION_IGUAL expresiones_asignacion
        | expresiones_unarias DIVISION_IGUAL expresiones_asignacion
        ;

expresion_opcional
        : %empty
        | expresiones_asignacion
        ;

// DECLARACIONES
especificador_tipo_not_unsigned
        : BOOL    { $$ = copiarCadena("bool"); }
        | FLOAT   { $$ = copiarCadena("float"); }
        | DOUBLE  { $$ = copiarCadena("double"); }
        ;

especificador_tipo_unsigned
        : INT    { $$ = copiarCadena("int"); }
        | CHAR   { $$ = copiarCadena("char"); }
        | SHORT  { $$ = copiarCadena("short"); }
        | LONG   { $$ = copiarCadena("long"); }
        ;

declaracion_variable
        : especificador_tipo_not_unsigned lista_declaradores ';'
                { registrarVariables($1, $2); }
        | especificador_tipo_unsigned lista_declaradores ';'
                { registrarVariables($1, $2); }
        | SIGNED especificador_tipo_unsigned lista_declaradores ';'
                { registrarVariables(concatenarTipo("signed", $2), $3); }
        | UNSIGNED especificador_tipo_unsigned lista_declaradores ';'
                { registrarVariables(concatenarTipo("unsigned", $2), $3); }
        ;

lista_declaradores
        : declarador                        { $$ = $1; }
        | lista_declaradores ',' declarador { $$ = encadenarVariable($1, $3); }
        ;

declarador
        : IDENTIFICADOR
                { $$ = crearNodoVariable($1, @1.first_line); }
        | IDENTIFICADOR '=' expresiones_asignacion
                { $$ = crearNodoVariable($1, @1.first_line); }
        ;

// SENTENCIAS
sentencia
        : sentencia_expresion
        | sentencia_compuesta
        | sentencia_seleccion
        | sentencia_iteracion
        | sentencia_etiquetada
        | sentencia_salto
        ;

sentencia_expresion
        : ';'
        | expresiones_asignacion ';'
        ;

sentencia_compuesta
        : '{' '}'
        | '{' lista_bloque_items '}'
        ;

lista_bloque_items
        : bloque_item
        | lista_bloque_items bloque_item
        ;

bloque_item
        : declaracion_variable
        | sentencia
        | error ';'
                { yyerrok; }
        ;

sentencia_seleccion
        : IF '(' expresiones_asignacion ')' sentencia
                { agregarSentencia(copiarCadena("if"), @1.first_line, @1.first_column); }
        | IF '(' expresiones_asignacion ')' sentencia ELSE sentencia
                { agregarSentencia(copiarCadena("if/else"), @1.first_line, @1.first_column); }
        | SWITCH '(' expresiones_asignacion ')' sentencia
                { agregarSentencia(copiarCadena("switch"), @1.first_line, @1.first_column); }
        ;


sentencia_iteracion
        : WHILE '(' expresiones_asignacion ')' sentencia
                { agregarSentencia(copiarCadena("while"), @1.first_line, @1.first_column); }
        | DO sentencia WHILE '(' expresiones_asignacion ')' ';'
                { agregarSentencia(copiarCadena("do/while"), @1.first_line, @1.first_column); }
        | FOR '(' expresion_opcional ';' expresion_opcional ';' expresion_opcional ')' sentencia
                { agregarSentencia(copiarCadena("for"), @1.first_line, @1.first_column); }
        ;

sentencia_etiquetada
        : CASE  expresiones_asignacion ':' sentencia
                { agregarSentencia(copiarCadena("case"), @1.first_line, @1.first_column); }
        | DEFAULT ':' sentencia
                { agregarSentencia(copiarCadena("default"), @1.first_line, @1.first_column); }
        ;

sentencia_salto
        : CONTINUE ';'
                { agregarSentencia(copiarCadena("continue"), @1.first_line, @1.first_column); }
        | BREAK ';'
                { agregarSentencia(copiarCadena("break"), @1.first_line, @1.first_column); }
        | RETURN ';'
                { agregarSentencia(copiarCadena("return"), @1.first_line, @1.first_column); }
        | RETURN expresiones_asignacion ';'
                { agregarSentencia(copiarCadena("return"), @1.first_line, @1.first_column); }
        ;


%%
/* Fin de la sección de reglas gramaticales */

/* Inicio de la sección de epílogo (código de usuario) */


extern FILE *yyin;

int main(int argc, char *argv[]) {

    if (argc < 2) {
        printf("Uso incorrecto. Ejecucion esperada: %s <ruta_archivo.i>\n", argv[0]);
        return 1;
    }

    // Guardar ruta para extraer líneas en caso de error
    configurarRutaArchivo(argv[1]);

    FILE *archivo = fopen(argv[1], "r");
    if (archivo == NULL) {
        perror("Error al abrir el archivo"); //esto deberia mandar el codigo de error de la no apertura
        return 1;
    }

    yyin = archivo;
    inicializarUbicacion();

    yyparse();
    fclose(archivo);


    generarReporteFinal();
    liberarMemoria();

    return 0;
}

	/* Definición de la funcion yyerror para reportar errores, necesaria para que la funcion yyparse del analizador sintáctico pueda invocarla para reportar un error */
void yyerror(const char* literalCadena) {
        /* Registrar el error en la estructura dinámica para el Listado 4 */
        char* lineaTexto = obtenerLineaCodigo(yylloc.first_line);
        agregarSintaxisInvalida(lineaTexto, yylloc.first_line);
}

/* Fin de la sección de epílogo (código de usuario) */
