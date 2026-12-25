%{
#include <iostream>
#include <cmath>
#include <string>
#include <iomanip>
#include <cstdio>
// tabla_simbolos.h define Numero, Figura y funciones auxiliares
// Necesitamos que el header generado por Bison conozca esos tipos;
// se usa %code requires más abajo para asegurarlo.
using namespace std;

extern FILE *yyin;
extern FILE *yyout;
extern int yynerrs;  // Variable que cuenta los errores sintácticos
%}

%code requires {
#include "tabla_simbolos.h"
}

%{
// Variables globales para almacenar la información de la asignación pendiente
#include "tabla_simbolos.h"
struct AsignacionPendiente {
    string nombre;
    Numero valor;
    bool actualizar; // true si la variable ya existe y debe actualizarse
    bool valida;     // false si hay errores
} asignacion_actual;

bool error_semantico = false;
string mensaje_error = "";

// Elementos externos al analizador sintáctico
extern int yylex();
extern char* yytext;

// Gestión de líneas (cada instrucción)
int n_linea;

// Función para reportar errores sintácticos (se muestran en terminal)
void yyerror(const char* s){
    cerr << "Error sintáctico en la instrucción " << n_linea << endl;
    // Invalidamos cualquier asignación pendiente
    asignacion_actual.valida = false;
}
%}

%union{
    float c_real;
    char c_cadena[20];
    Numero num;
    Figura fig;
}

%start entrada
%token ASIGNACION
%token DIV
%token LE GE EQ NE AND OR NOT
%token <num> VALOR_LOGICO

%token SALIR
%token COMENTARIO

%token VARIABLES
%token FIGURAS
%token IMAGEN

%token FINIMAGEN
%token PONER BORRAR PAUSA HORIZONTAL VERTICAL

%token <c_real> NUMERO
%token <c_cadena> IDENTIFICADOR CADENA

%type <num> expr
%type <num> expr_num
%type <num> expr_log
%type <num> asignacion
%type <fig> figura

%left OR
%left AND
%left EQ NE
%left '<' LE '>' GE
%left '+' '-'
%left '*' '/' DIV '%'
%left mas
%left menos
%right NOT

%%

entrada
    : { error_semantico = false; mensaje_error = ""; asignacion_actual.valida = true; }
    | VARIABLES bloque_variables FIGURAS bloque_figuras bloque_definiciones
    | FIGURAS bloque_figuras bloque_definiciones
    | error
    ;

bloque_variables
    :
    | IDENTIFICADOR secuencia_variables '\n' bloque_variables
    | asignacion '\n' bloque_variables
    | IDENTIFICADOR ASIGNACION expr
    | error
    ;

secuencia_variables
    : IDENTIFICADOR
    | secuencia_variables ',' secuencia_variables
    ;

bloque_figuras
    :
    | IDENTIFICADOR ASIGNACION figura '\n' bloque_figuras
    | error
    ;

bloque_definiciones
    :
    | imagen cuerpo_imagen FINIMAGEN '\n' bloque_definiciones
    | error
    ;

imagen
    : IMAGEN '(' expr_num ',' expr_num ',' CADENA ')'
    ;

cuerpo_imagen
    :
    | instruccion '\n' cuerpo_imagen
    ;

instruccion
    : PONER IDENTIFICADOR
    | BORRAR IDENTIFICADOR
    | PAUSA expr_num
    /* el resultado de expr_num debe ser un entero */
    | HORIZONTAL IDENTIFICADOR expr_num
    | VERTICAL IDENTIFICADOR expr_num
    ;

figura
    : '<' IDENTIFICADOR ',' expr_num ',' expr_num ',' expr_num ',' color '>'
    ;

color
    : IDENTIFICADOR
    ;

asignacion
    : IDENTIFICADOR ASIGNACION expr {
          string var = $1;
          if (error_semantico) {
              // Error semántico durante la evaluación de la expresión
              asignacion_actual.valida = false;
              Numero dummy;
              dummy.tipo = TIPO_ENTERO;
              dummy.i_val = 0;
              dummy.f_val = 0;
              $$ = (existeVar(var) ? obtenerVar(var) : dummy);
          } else {
              // Preparamos la asignación pero no la ejecutamos todavía
              if (existeVar(var)) {
                  Numero oldVal = obtenerVar(var);
                  if (oldVal.tipo != $3.tipo) {
                      if (oldVal.tipo == TIPO_ENTERO && $3.tipo == TIPO_REAL)
                          mensaje_error = "la variable " + var + " es de tipo entero y no se le puede asignar un valor real";
                      else if (oldVal.tipo == TIPO_REAL && $3.tipo == TIPO_ENTERO)
                          mensaje_error = "la variable " + var + " es de tipo real y no se le puede asignar un valor entero";
                      else
                          mensaje_error = "la variable " + var + " es de tipo " +
                                          (oldVal.tipo == TIPO_ENTERO ? "entero" : (oldVal.tipo == TIPO_REAL ? "real" : "lógico")) +
                                          " y no se le puede asignar un valor de otro tipo";
                      error_semantico = true;
                      asignacion_actual.valida = false;
                      $$ = oldVal;
                  } else {
                      // Guardar para actualizar al final de la línea
                      asignacion_actual.nombre = var;
                      asignacion_actual.valor = $3;
                      asignacion_actual.actualizar = true;
                      $$ = $3;
                  }
              } else {
                  // Guardar para insertar al final de la línea
                  asignacion_actual.nombre = var;
                  asignacion_actual.valor = $3;
                  asignacion_actual.actualizar = false;
                  $$ = $3;
              }
          }
      }
    ;

expr
    :  expr_num { $$ = $1; }
    | expr_log { $$ = $1; }
    ;

/* Expresiones numéricas */
expr_num
    : NUMERO {
          Numero temp;
          // Si no se detecta el punto decimal, el número es entero
          string numStr(yytext);
          if (numStr.find('.') == string::npos) {
              temp.tipo = TIPO_ENTERO;
              temp.i_val = (int)$1;
          } else {
              temp.tipo = TIPO_REAL;
          }
          temp.f_val = $1;
          $$ = temp;
      }
    | IDENTIFICADOR {
          string var = $1;
          if (!existeVar(var)) {
              mensaje_error = "la variable " + var + " no está definida";
              error_semantico = true;
              Numero temp;
              temp.tipo = TIPO_ENTERO;
              temp.i_val = 0;
              temp.f_val = 0;
              $$ = temp;
          } else {
              Numero val = obtenerVar(var);
              if (val.tipo == TIPO_LOGICO) {
                  mensaje_error = "variables de tipo lógico no pueden aparecer en la parte derecha de una asignación";
                  error_semantico = true;
              }
              $$ = val;
          }
      }
    | expr_num '+' expr_num {
          Numero temp;
          if ($1.tipo == TIPO_ENTERO && $3.tipo == TIPO_ENTERO) {
              temp.tipo = TIPO_ENTERO;
              temp.i_val = $1.i_val + $3.i_val;
              temp.f_val = temp.i_val;
          } else {
              temp.tipo = TIPO_REAL;
              temp.f_val = ($1.tipo == TIPO_ENTERO ? $1.i_val : $1.f_val) +
                           ($3.tipo == TIPO_ENTERO ? $3.i_val : $3.f_val);
              temp.i_val = (int)temp.f_val;
          }
          $$ = temp;
      }
    | expr_num '-' expr_num {
          Numero temp;
          if ($1.tipo == TIPO_ENTERO && $3.tipo == TIPO_ENTERO) {
              temp.tipo = TIPO_ENTERO;
              temp.i_val = $1.i_val - $3.i_val;
              temp.f_val = temp.i_val;
          } else {
              temp.tipo = TIPO_REAL;
              temp.f_val = ($1.tipo == TIPO_ENTERO ? $1.i_val : $1.f_val) -
                           ($3.tipo == TIPO_ENTERO ? $3.i_val : $3.f_val);
              temp.i_val = (int)temp.f_val;
          }
          $$ = temp;
      }
    | expr_num '*' expr_num {
          Numero temp;
          if ($1.tipo == TIPO_ENTERO && $3.tipo == TIPO_ENTERO) {
              temp.tipo = TIPO_ENTERO;
              temp.i_val = $1.i_val * $3.i_val;
              temp.f_val = temp.i_val;
          } else {
              temp.tipo = TIPO_REAL;
              temp.f_val = ($1.tipo == TIPO_ENTERO ? $1.i_val : $1.f_val) *
                           ($3.tipo == TIPO_ENTERO ? $3.i_val : $3.f_val);
              temp.i_val = (int)temp.f_val;
          }
          $$ = temp;
      }
    | expr_num '/' expr_num {
          Numero temp;
          // División: se comprueba división por cero
          if (($3.tipo == TIPO_ENTERO && $3.i_val == 0) ||
              ($3.tipo == TIPO_REAL && $3.f_val == 0)) {
              mensaje_error = "división por cero";
              error_semantico = true;
              temp.tipo = TIPO_REAL;
              temp.i_val = 0;
              temp.f_val = 0;
          } else {
              temp.tipo = TIPO_REAL;
              temp.f_val = ($1.tipo == TIPO_ENTERO ? $1.i_val : $1.f_val) /
                           ($3.tipo == TIPO_ENTERO ? $3.i_val : $3.f_val);
              temp.i_val = (int)temp.f_val;
          }
          $$ = temp;
      }
    | expr_num DIV expr_num {
          Numero temp;
          // "div" requiere operandos enteros; en caso contrario se marca error semántico
          if ($1.tipo != TIPO_ENTERO || $3.tipo != TIPO_ENTERO) {
              mensaje_error = "el operador 'div' requiere operandos enteros";
              error_semantico = true;
              temp.tipo = TIPO_ENTERO;
              temp.i_val = 0;
              temp.f_val = 0;
          } else if ($3.i_val == 0) {
              mensaje_error = "división por cero";
              error_semantico = true;
              temp.tipo = TIPO_ENTERO;
              temp.i_val = 0;
              temp.f_val = 0;
          } else {
              temp.tipo = TIPO_ENTERO;
              temp.i_val = $1.i_val / $3.i_val;
              temp.f_val = temp.i_val;
          }
          $$ = temp;
      }
    | expr_num '%' expr_num {
          Numero temp;
          // El operador '%' requiere operandos enteros
          if ($1.tipo != TIPO_ENTERO || $3.tipo != TIPO_ENTERO) {
              mensaje_error = "se usa el operador % con operandos reales";
              error_semantico = true;
              temp.tipo = TIPO_ENTERO;
              temp.i_val = 0;
              temp.f_val = 0;
          } else if ($3.i_val == 0) {
              mensaje_error = "división por cero";
              error_semantico = true;
              temp.tipo = TIPO_ENTERO;
              temp.i_val = 0;
              temp.f_val = 0;
          } else {
              temp.tipo = TIPO_ENTERO;
              temp.i_val = $1.i_val % $3.i_val;
              temp.f_val = temp.i_val;
          }
          $$ = temp;
      }
    | '-' expr_num %prec menos {
          Numero temp;
          if ($2.tipo == TIPO_ENTERO) {
              temp.tipo = TIPO_ENTERO;
              temp.i_val = -$2.i_val;
              temp.f_val = temp.i_val;
          } else {
              temp.tipo = TIPO_REAL;
              temp.f_val = -$2.f_val;
              temp.i_val = (int)temp.f_val;
          }
          $$ = temp;
      }
    | '+' expr_num %prec mas { $$ = $2; }
    | '(' expr_num ')' { $$ = $2; }
    ;

/* Expresiones lógicas */
expr_log
    : VALOR_LOGICO { $$ = $1; }
    | expr_num '<' expr_num {
          Numero temp;
          temp.tipo = TIPO_LOGICO;
          float val1 = ($1.tipo == TIPO_ENTERO ? $1.i_val : $1.f_val);
          float val2 = ($3.tipo == TIPO_ENTERO ? $3.i_val : $3.f_val);
          temp.b_val = (val1 < val2);
          $$ = temp;
      }
    | expr_num '>' expr_num {
          Numero temp;
          temp.tipo = TIPO_LOGICO;
          float val1 = ($1.tipo == TIPO_ENTERO ? $1.i_val : $1.f_val);
          float val2 = ($3.tipo == TIPO_ENTERO ? $3.i_val : $3.f_val);
          temp.b_val = (val1 > val2);
          $$ = temp;
      }
    | expr_num LE expr_num {
          Numero temp;
          temp.tipo = TIPO_LOGICO;
          float val1 = ($1.tipo == TIPO_ENTERO ? $1.i_val : $1.f_val);
          float val2 = ($3.tipo == TIPO_ENTERO ? $3.i_val : $3.f_val);
          temp.b_val = (val1 <= val2);
          $$ = temp;
      }
    | expr_num GE expr_num {
          Numero temp;
          temp.tipo = TIPO_LOGICO;
          float val1 = ($1.tipo == TIPO_ENTERO ? $1.i_val : $1.f_val);
          float val2 = ($3.tipo == TIPO_ENTERO ? $3.i_val : $3.f_val);
          temp.b_val = (val1 >= val2);
          $$ = temp;
      }
    | expr_num EQ expr_num {
          Numero temp;
          temp.tipo = TIPO_LOGICO;
          float val1 = ($1.tipo == TIPO_ENTERO ? $1.i_val : $1.f_val);
          float val2 = ($3.tipo == TIPO_ENTERO ? $3.i_val : $3.f_val);
          temp.b_val = (val1 == val2);
          $$ = temp;
      }
    | expr_log EQ expr_log {
          Numero temp;
          temp.tipo = TIPO_LOGICO;
          temp.b_val = ($1.b_val == $3.b_val);
          $$ = temp;
      }
    | expr_num NE expr_num {
          Numero temp;
          temp.tipo = TIPO_LOGICO;
          float val1 = ($1.tipo == TIPO_ENTERO ? $1.i_val : $1.f_val);
          float val2 = ($3.tipo == TIPO_ENTERO ? $3.i_val : $3.f_val);
          temp.b_val = (val1 != val2);
          $$ = temp;
      }
    | expr_log NE expr_log {
          Numero temp;
          temp.tipo = TIPO_LOGICO;
          temp.b_val = ($1.b_val != $3.b_val);
          $$ = temp;
      }
    | expr_log AND expr_log {
          Numero temp;
          temp.tipo = TIPO_LOGICO;
          temp.b_val = $1.b_val && $3.b_val;
          $$ = temp;
      }
    | expr_log OR expr_log {
          Numero temp;
          temp.tipo = TIPO_LOGICO;
          temp.b_val = $1.b_val || $3.b_val;
          $$ = temp;
      }
    | NOT expr_log {
          Numero temp;
          temp.tipo = TIPO_LOGICO;
          temp.b_val = !$2.b_val;
          $$ = temp;
      }
    | '(' expr_log ')' { $$ = $2; }
    ;

%%

int main(int argc, char *argv[]){
    if (argc < 3) {
        cerr << "Uso: " << argv[0] << " <fichero_entrada> <fichero_salida>" << endl;
        return 1;
    }

    yyin = fopen(argv[1], "r");
    if (!yyin) {
        cerr << "Error al abrir el fichero de entrada: " << argv[1] << endl;
        return 1;
    }
    
    yyout = fopen(argv[2], "w");
    if (!yyout) {
        cerr << "Error al abrir el fichero de salida: " << argv[2] << endl;
        return 1;
    }
    
    n_linea = 1;
    
    yyparse();
    
    // Se vuelca la tabla de símbolos en el fichero de salida
    volcarTabla(yyout);
    
    fclose(yyin);
    fclose(yyout);
    
    return 0;
}