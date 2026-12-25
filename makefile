# Autores: Abdel Wahed Mahfoud Mouhandizi

CXX = g++
CXXFLAGS = -Wno-deprecated
OBJ = expresiones.o lexico.o tabla_simbolos.o
INPUT ?= ejemplos/ejemplo/ejemplo.ima
OUTPUT ?= salida.txt
REQ_BINS = flex bison g++

all: deps calculadora

check-deps:
	@for bin in $(REQ_BINS); do \
		if ! command -v $$bin >/dev/null 2>&1; then \
			echo "Falta dependencia: $$bin"; \
			exit 1; \
		fi; \
	done

deps:
	@missing=""; \
	for bin in $(REQ_BINS); do \
		if ! command -v $$bin >/dev/null 2>&1; then \
			missing="$$missing $$bin"; \
		fi; \
	done; \
	if [ -z "$$missing" ]; then \
		echo "Dependencias OK: $(REQ_BINS)"; \
		exit 0; \
	fi; \
	echo "Intentando instalar dependencias faltantes:$$missing"; \
	if [ "$$(id -u)" -eq 0 ]; then SUDO=""; \
	elif command -v sudo >/dev/null 2>&1; then SUDO="sudo"; \
	else SUDO=""; fi; \
	if command -v apt-get >/dev/null 2>&1; then \
		$$SUDO apt-get update && $$SUDO apt-get install -y flex bison g++; \
	elif command -v dnf >/dev/null 2>&1; then \
		$$SUDO dnf install -y flex bison gcc-c++; \
	elif command -v yum >/dev/null 2>&1; then \
		$$SUDO yum install -y flex bison gcc-c++; \
	elif command -v pacman >/dev/null 2>&1; then \
		$$SUDO pacman -Sy --noconfirm flex bison gcc; \
	elif command -v zypper >/dev/null 2>&1; then \
		$$SUDO zypper --non-interactive install flex bison gcc-c++; \
	elif command -v apk >/dev/null 2>&1; then \
		$$SUDO apk add --no-cache flex bison g++; \
	elif command -v brew >/dev/null 2>&1; then \
		brew install flex bison gcc; \
	else \
		echo "No se detecta un gestor soportado. Instala manualmente: $(REQ_BINS)"; \
		exit 1; \
	fi; \
	for bin in $(REQ_BINS); do \
		if ! command -v $$bin >/dev/null 2>&1; then \
			echo "No se pudo instalar $$bin. Instala dependencias manualmente."; \
			exit 1; \
		fi; \
	done; \
	echo "Dependencias instaladas correctamente"

calculadora: $(OBJ)
	$(CXX) -o $@ $(OBJ)

expresiones.c: expresiones.y
	bison -d -v -o expresiones.c expresiones.y

expresiones.h: expresiones.c

lex.yy.c: lexico.l expresiones.h
	flex -o lex.yy.c lexico.l

expresiones.o: expresiones.c tabla_simbolos.h
	$(CXX) -c $(CXXFLAGS) -o $@ expresiones.c

lexico.o: lex.yy.c expresiones.h tabla_simbolos.h
	$(CXX) -c $(CXXFLAGS) -o $@ lex.yy.c

tabla_simbolos.o: tabla_simbolos.c tabla_simbolos.h
	$(CXX) -c $(CXXFLAGS) -o $@ tabla_simbolos.c

run: deps calculadora
	./calculadora $(INPUT) $(OUTPUT)

test: run
	@echo "Salida generada en $(OUTPUT)"

clean:
	rm -f lex.yy.c expresiones.c expresiones.h expresiones.output *.o calculadora salida.txt

.PHONY: all clean run test deps check-deps
