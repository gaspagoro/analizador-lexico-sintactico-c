# TP3
## Bison para reconocimiento de estructuras sintácticas

### Ficha técnica
- **Estándar de C utilizado**: ANSI C 89 90
- **Compilador de C utilizado**: GCC
- **Versión mínima del compilador de C utilizada**:13.3.0
- **Versión mínima de *flex* necesaria**:  2.5.4
- **Versión mínima de *bison* necesaria**: 2.4.1
- **Secuencia de comandos utilizados para compilar y ejecutar el programa**: bison -d -o src/parser.tab.c src/parser.y
flex -o src/scanner.lex.yy.c src/scanner.l
gcc -std=gnu11 -Wall -g3 -o bin/tp3 src/general.c src/scanner.lex.yy.c src/parser.tab.c -lm
```bash
make all
./bin/tp3 'archivo.i'
```
