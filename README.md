# Analizador Léxico, Sintáctico y Semántico para ANSI C (C89/C90)

Implementación incremental del *front-end* de un compilador de **ANSI C (C89/C90)** desarrollado en lenguaje **C** junto con **Flex** y **Bison**, como proyecto práctico anual para la materia *Sintaxis y Semántica de los Lenguajes* (Ingeniería en Sistemas de Información – UTN FRBA).

El repositorio evoluciona a lo largo de cuatro etapas progresivas: desde un autómata finito determinístico puro en C hasta un analizador completo con gramática independiente de contexto, tabla de símbolos, validaciones semánticas y recuperación ante errores.

## Tecnologías y conceptos aplicados

- **Lenguaje:** C (ANSI C / manejo de memoria dinámica, punteros y estructuras de datos)
- **Herramientas de compilación:** Flex (generador de analizadores léxicos), Bison (generador de analizadores sintácticos) y GCC
- **Teoría de compiladores:** Autómatas Finitos Determinísticos (AFD), Expresiones Regulares, Gramáticas Independientes de Contexto (GIC), Tabla de Símbolos (TS) y recuperación de errores
- **Control de versiones:** Git y GitHub (trabajo colaborativo con ramas y Pull Requests)

## Estructura del proyecto

### `TP1/` — Reconocimiento de constantes enteras (AFD en C)
- Implementación desde cero de un **Autómata Finito Determinístico (AFD)** que lee carácter a carácter cadenas separadas por coma desde un archivo de entrada.
- Clasificación según estado final en constantes enteras **Decimales**, **Octales**, **Hexadecimales** o **No reconocidas**, siguiendo el estándar ANSI C.

### `TP2/` — Analizador Léxico (Scanner con Flex)
- Reconocimiento de todas las categorías léxicas de ANSI C sobre archivos preprocesados (`.i`): constantes enteras (con/sin sufijo), reales, caracteres (simples y secuencias de escape simples, octales y hexadecimales), literales cadena, palabras reservadas, identificadores, operadores y signos de puntuación.
- Generación de un reporte estructurado por `stdout` con:
  - Identificadores ordenados alfabéticamente y frecuencia de aparición.
  - Literales cadena ordenados por longitud ascendente.
  - Palabras reservadas clasificadas por categoría sintáctica con línea y columna.
  - Constantes con conversiones a decimal, suma acumulada, mantisa/parte entera y orden de aparición.
  - Operadores/puntuación con contador y reporte de cadenas no reconocidas con ubicación exacta.

### `TP3/` — Analizador Sintáctico (Parser con Bison + Flex)
- Implementación de una gramática de ANSI C para reconocer expresiones (primarias, postfijas, unarias, aritméticas, relacionales, de igualdad, lógicas y de asignación), declaraciones de variables y prototipos, sentencias de control (`if/else`, `switch`, `while`, `do/while`, `for`, `case/default`, `break`, `continue`, `return`) y definiciones globales.
- **Recuperación de errores:** captura de errores léxicos y sintácticos (token `error` en Bison) retomando el análisis en el siguiente `;` o salto de línea `\n`.
- Reporte de variables declaradas, funciones declaradas/definidas (con parámetros y tipo de retorno), sentencias reconocidas (con línea y columna) y listado de errores sintácticos y léxicos.

### `TP4/` — Analizador Semántico y Tabla de Símbolos (Integrador)
- Integración completa del análisis léxico, sintáctico y semántico mediante rutinas semánticas y una **Tabla de Símbolos (TS)** para archivos `.i`.
- **Validaciones semánticas implementadas:**
  - Control de tipos en operaciones binarias (multiplicación `*`) y compatibilidad en inicializaciones y retornos.
  - Control de símbolos: detección de identificadores sin declarar, redeclaraciones, redefiniciones y colisiones de tipos entre variables y funciones.
  - Validación de invocaciones a funciones: verificación de existencia, cantidad y tipo de argumentos, y uso indebido de retornos `void`.
  - Validación de asignaciones: control de variables `const` (solo lectura) y verificación de valor-L modificable.
  - Validación de sentencias `return` respecto al tipo declarado de la función.
- Reporte final unificado con variables, funciones y detalle de errores semánticos, sintácticos y léxicos indicando línea y columna.

## Compilación y ejecución

Cada carpeta (`TP1/` a `TP4/`) contiene su propio código fuente y casos de prueba. Para compilar y ejecutar desde una terminal con `gcc`, `flex`, `bison` y `make` instalados:

```bash
# Ingresar a la carpeta del trabajo práctico deseado
cd TP4

# Compilar (ajustar según el Makefile o archivos fuente de la carpeta)
make

# Ejecutar pasando un archivo de prueba por entrada estándar o argumento
./bin/analizador < tests/ejemplo.i
```

## Trabajo en equipo y mi rol

Proyecto desarrollado de forma colaborativa en equipo para la cursada de la UTN FRBA, trabajando de manera iterativa a lo largo de las cuatro entregas mediante Git (ramas, *Pull Requests* y resolución de conflictos).

- **Participación transversal:** Colaboré activamente en todas las etapas del analizador —desde la lógica del autómata en C y las reglas léxicas/sintácticas en Flex y Bison, hasta la Tabla de Símbolos y las validaciones semánticas.
- **Integración y pruebas:** Participé en el armado de los reportes de salida, revisión de código, *debugging* de memoria y validación contra los casos de prueba de cada entrega.
