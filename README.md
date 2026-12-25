# ima-compiler

Compilador sencillo de expresiones hecho con Flex y Bison.

## Que incluye

- Analizador lexico: `lexico.l`
- Analizador sintactico: `expresiones.y`
- Tabla de simbolos: `tabla_simbolos.c`, `tabla_simbolos.h`
- Ejemplos de entrada/salida en `ejemplos/`

## Requisitos

- `flex`
- `bison`
- `g++`
- `make`

> `make` intenta instalar automaticamente `flex`, `bison` y `g++` si faltan (puede pedir permisos de administrador).

## Compilacion y ejecucion

```bash
make
```

> El objetivo `all` solo construye `calculadora`.

Ejecucion con un ejemplo:

```bash
make run INPUT=ejemplos/ejemplo/ejemplo.ima OUTPUT=salida.txt
```

## Limpieza

```bash
make clean
```

## Licencia

Este proyecto se distribuye bajo la **GNU General Public License v3.0**. Consulta `LICENSE`.

