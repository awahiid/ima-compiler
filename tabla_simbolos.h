#pragma once
#include <string>
#include <map>
#include <stdio.h>
using namespace std;

typedef enum { TIPO_ENTERO, TIPO_REAL, TIPO_LOGICO } TipoValor;

typedef struct {
    TipoValor tipo;
    int i_val;
    float f_val;
    bool b_val;
} Numero;

typedef enum { TIPO_CUADRADO, TIPO_RECTANGULO, TIPO_CIRCULO } TipoFigura;

typedef struct {
  TipoFigura tipo;

  int posF;
  int posC;
  int  lado;
  int alto;
  int ancho;
  int radio;
  int color;
} Figura;

extern map<string, Numero> tablaSimbolos;

void insertarVar (const string &id, const Numero &valor);
bool existeVar (const string &id);
Numero obtenerVar(const string &id);
void actualizarVar(const string &id, const Numero &valor);
void volcarTabla(FILE *out);