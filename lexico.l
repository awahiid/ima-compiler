%{
#include "expresiones.h"
#include <string.h>
using namespace std;

%}

%option noyywrap

%%
[sS][aA][lL][iI][rR]	     return SALIR;
":="                         return ASIGNACION;  // Nuevo token para el operador de asignación
"div"                        return DIV;         // Nuevo token para la división entera
"<"                          return '<';
"<="                         return LE;
">"                          return '>';
">="                         return GE;
"=="                         return EQ;
"!="                         return NE;
"and"                        return AND;
"or"                         return OR;
"not"                        return NOT;
"true"                       { yylval.num.tipo = TIPO_LOGICO; yylval.num.b_val = true; return VALOR_LOGICO; }
"false"                      { yylval.num.tipo = TIPO_LOGICO; yylval.num.b_val = false; return VALOR_LOGICO; }
[0-9]+\.[0-9]*		         { yylval.c_real = atof(yytext); return NUMERO; }
[0-9]*\.[0-9]+	             { yylval.c_real = atof(yytext); return NUMERO; }
[0-9]+			             { yylval.c_real = atof(yytext); return NUMERO; }
[A-Za-zñÑ_][A-Za-zñÑ0-9_]*   { strncpy(yylval.c_cadena, yytext, 19); yylval.c_cadena[19] = '\0'; return IDENTIFICADOR; }
\n				             return (yytext[0]);

[\t ]			;
"//".*                       { return COMENTARIO; }
. 				             return (yytext[0]); //si no se reconoce, se pasa tal cual al analizador sintáctico
%%