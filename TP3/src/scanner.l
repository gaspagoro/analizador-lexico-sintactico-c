
/* Inicio de la sección de definiciones. Aquí: */
    /* 1. Cualquier texto sangrado o encerrado entre '%{' y '%}' (estos últimos dos sin sangrar en líneas ocupadas únicamente por ellos) se copia íntegramente al archivo de salida del analizador léxico (scanner) generado (*.lex.yy.c) */
        /* De esas formas podemos poner declaraciones y definiciones de C y directivas del preprocesador */
    /* 2. Los comentarios (sólo hay de múltiples líneas) sin sangría también se copian tal cual al archivo de salida del analizador léxico (scanner) generado (*.lex.yy.c) */

%{

#include <stdlib.h>
#include <string.h>

#include "general.h"

/* Es indispensable que incluyamos el archivo de cabecera con las definiciones de YACC (*.tab.h) que se genera a partir del archivo fuente de YACC (*.y) */
#include "parser.tab.h"

%}

    /* La siguiente línea define explícitamente a yytext como un puntero a un caracter ( char* yytext; ). Ésta es la opción por defecto si no se pone nada. */
%pointer
    /* Con la siguiente opción la función de análisis int yylex(void); se comporta como si en la sección de usuario existiera la función int yywrap(void) return 1; la cual devuelve verdadero (no-cero), haciendo que una vez que la función de análisis int yylex(void) reciba una indicación de EOF desde YY_INPUT, asuma que no hay nada más para analizar de yyin y finalice (haciendo un return 0;) */
%option noyywrap

    /* Condiciones de arranque inclusivas */
/* %s */
    /* Condiciones de arranque exclusivas */

    /* Declaraciones con cada nombre y su definición; se utilizan para simplificar las reglas */
nondigito               [_a-zA-Z]
digito                  [0-9]
decimal                 [1-9]{digito}*
octalDigito             [0-7]
octal                   0{octalDigito}*
hexaDigito              [0-9a-fA-F]
hexadecimal             0[xX]{hexaDigito}+
realPuntoInicial        "."[0-9]+([eE][-+]?[0-9]+)?[dDfFlL]?
realConPunto            [0-9]+"."[0-9]*([eE][-+]?[0-9]+)?[dDfFlL]?
realSoloExponencial     [0-9]+[eE][-+]?[0-9]+[dDfFlL]?
real                    {realPuntoInicial}|{realConPunto}|{realSoloExponencial}
constanteCaracter       \'([a-zA-Z]|(\\n)|(\\t)|(\\{octal})|(\\{hexadecimal}))\'
literalCadena           \".*\"
identificador           {nondigito}({nondigito}|{digito})*
noReconocido            [^ \t\n()\[\]{}.*+\-~!&?|/%<>#,:=;^"']+


%%

    reinicializarUbicacion();



"bool" { yylloc.last_column += yyleng; return BOOL; }

"+" { yylloc.last_column += yyleng; return '+'; }

"-" { yylloc.last_column += yyleng; return '-'; }

"*" { yylloc.last_column += yyleng; return '*'; }

"/" { yylloc.last_column += yyleng; return '/'; }

"^" { yylloc.last_column += yyleng; return '^'; }

"(" { yylloc.last_column += yyleng; return '('; }

")" { yylloc.last_column += yyleng; return ')'; }

"," { yylloc.last_column += yyleng; return ','; }

"<" { yylloc.last_column += yyleng; return '<'; }

">" { yylloc.last_column += yyleng; return '>'; }

"=" { yylloc.last_column += yyleng; return '='; }

";" { yylloc.last_column += yyleng; return ';'; }

"{" { yylloc.last_column += yyleng; return '{'; }

"}" { yylloc.last_column += yyleng; return '}'; }

":" { yylloc.last_column += yyleng; return ':'; }

"-=" { yylloc.last_column += yyleng; return MENOS_IGUAL; }

"+=" { yylloc.last_column += yyleng; return MAS_IGUAL; }

"*=" { yylloc.last_column += yyleng; return MULTIPLICACION_IGUAL; }

"/=" { yylloc.last_column += yyleng; return DIVISION_IGUAL; }

"&&" { yylloc.last_column += yyleng; return AND; }

"||" { yylloc.last_column += yyleng; return OR; }

"++" { yylloc.last_column += yyleng; return MAS_MAS; }

"--" { yylloc.last_column += yyleng; return MENOS_MENOS; }

"<=" { yylloc.last_column += yyleng; return MENOR_IGUAL; }

">=" { yylloc.last_column += yyleng; return MAYOR_IGUAL; }

"==" { yylloc.last_column += yyleng; return IGUAL_IGUAL; }

"!=" { yylloc.last_column += yyleng; return DISTINTO; }

"if" { yylloc.last_column += yyleng; return IF; }

"else" { yylloc.last_column += yyleng; return ELSE; }

"switch" { yylloc.last_column += yyleng; return SWITCH; }

"while" { yylloc.last_column += yyleng; return WHILE; }

"do" { yylloc.last_column += yyleng; return DO; }

"for" { yylloc.last_column += yyleng; return FOR; }

"case" { yylloc.last_column += yyleng; return CASE; }

"default" { yylloc.last_column += yyleng; return DEFAULT; }

"continue" { yylloc.last_column += yyleng; return CONTINUE; }

"break" { yylloc.last_column += yyleng; return BREAK; }

"return" { yylloc.last_column += yyleng; return RETURN; }

"void" { yylloc.last_column += yyleng; return VOID; }

"char" { yylloc.last_column += yyleng; return CHAR; }

"short" { yylloc.last_column += yyleng; return SHORT; }

"int" { yylloc.last_column += yyleng; return INT; }

"long" { yylloc.last_column += yyleng; return LONG; }

"float" { yylloc.last_column += yyleng; return FLOAT; }

"double" { yylloc.last_column += yyleng; return DOUBLE; }

"signed" { yylloc.last_column += yyleng; return SIGNED; }

"unsigned" { yylloc.last_column += yyleng; return UNSIGNED; }

{decimal} {
        yylloc.last_column += yyleng;
        yylval.entero = strtol(yytext, NULL, 0);
        return CONSTANTE_ENTERA;
    }

{octal} {
        yylloc.last_column += yyleng;
        yylval.entero = strtol(yytext, NULL, 0);
        return CONSTANTE_ENTERA;
    }

{hexadecimal} {
        yylloc.last_column += yyleng;
        yylval.entero = strtol(yytext, NULL, 0);
        return CONSTANTE_ENTERA;
    }

{real} {
        yylloc.last_column += yyleng;
        yylval.real = strtod(yytext, NULL);
        return CONSTANTE_REAL;
    }

{constanteCaracter} {
        yylloc.last_column += yyleng;
        if (yytext[1] == '\\') {
            switch (yytext[2]) {
                case 'n': yylval.caracter = '\n'; break;
                case 't': yylval.caracter = '\t'; break;
                default:  yylval.caracter = (char) strtol(yytext + 2, NULL, 0); break;
            }
        } else {
            yylval.caracter = yytext[1];
        }
        return CONSTANTE_CARACTER;
    }

{literalCadena} {
        yylloc.last_column += yyleng;
        yylval.cadena = (char*) malloc(yyleng + 1);
        strcpy(yylval.cadena, yytext);
        return CADENA;
    }

{identificador} {
        yylloc.last_column += yyleng;
        yylval.cadena = (char*) malloc(yyleng + 1);
        strcpy(yylval.cadena, yytext);
        return IDENTIFICADOR;
    }

[ \t]+ { yylloc.first_column = yylloc.last_column += yyleng; }

\n {
        yylloc.first_line = yylloc.last_line += yyleng;
        yylloc.first_column = yylloc.last_column = INICIO_CONTEO_COLUMNA;
    }

{noReconocido} {
        yylloc.last_column += yyleng;
        agregarNoReconocido(copiarCadena(yytext), yylloc.first_line, yylloc.first_column);
    }

    /* Reglas por defecto de Flex: */
        /* <*>.|\n { ECHO; } */
            /* (ECHO; escribe yytext en la salida del escáner: FILE* yyout (variable global a la cual por defecto se le asigna stdout)) */
        /* <<EOF>> { yyterminate(); } */
            /* (yyterminate(); hace que la función yylex finalice retornando un 0, indicando un fin-de-entrada (EOF)) */

%%
/* Fin de la sección de reglas */

/* Inicio de la sección de código de usuario, la cual: */
	/* 1. Se utiliza para rutinas de complemento que llaman al analizador léxico o son llamadas por este; la presencia de esta sección es opcional */
    /* 2. Toda esta sección simplemente se copia íntegramente al archivo de salida del analizador léxico (scanner) generado (*.lex.yy.c) */

/* Fin de la sección de código de usuario */
