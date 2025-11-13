# Autores: Abdel Wahed Mahfoud Mouhandizi

OBJ = expresiones.o lexico.o tabla_simbolos.o

all: calculadora
	./calculadora

calculadora: $(OBJ)	# segunda fase: generación del ejecutable
	g++ -o calculadora $(OBJ)

expresiones.o: expresiones.y	# Generación del analizador sintáctico en C
	bison -d -v -o expresiones.c expresiones.y
	g++ -c -Wno-deprecated -o expresiones.o expresiones.c

lexico.o: lexico.l	# Generación del analizador léxico en C
	flex lexico.l
	g++ -c -Wno-deprecated -o lexico.o lex.yy.c

tabla_simbolos.o: tabla_simbolos.c
	g++ -c -Wno-deprecated -o tabla_simbolos.o tabla_simbolos.c

clean:
	rm -f lex.yy.c expresiones.c expresiones.h expresiones.output *.o calculadora

.PHONY: clean all