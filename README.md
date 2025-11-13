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

## Compilacion y ejecucion

```bash
make
```

> El objetivo `all` construye `calculadora` y la ejecuta.

## Limpieza

```bash
make clean
```

## Licencia

Este proyecto se distribuye bajo la **GNU General Public License v3.0**. Consulta `LICENSE`.

