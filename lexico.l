%{
#include "expresiones.h"
#include <string.h>
using namespace std;

%}

%option noyywrap

%%
/* Palabras reservadas (case-insensitive) */
[Vv][Aa][Rr][Ii][Aa][Bb][Ll][Ee][Ss]    return VARIABLES;
[Ff][Ii][Gg][Uu][Rr][Aa][Ss]            return FIGURAS;
[Ii][Mm][Aa][Gg][Ee][Nn]                return IMAGEN;
[Ff][Ii][Nn][Ii][Mm][Aa][Gg][Ee][Nn]    return FINIMAGEN;
[Pp][Oo][Nn][Ee][Rr]                    return PONER;
[Bb][Oo][Rr][Rr][Aa][Rr]                return BORRAR;
[Pp][Aa][Uu][Ss][Aa]                    return PAUSA;
[Hh][Oo][Rr][Ii][Zz][Oo][Nn][Tt][Aa][Ll] return HORIZONTAL;
[Vv][Ee][Rr][Tt][Ii][Cc][Aa][Ll]        return VERTICAL;

"::="                        return ASIGNACION;
":="                         return ASIGNACION;  /* operador de asignación */
"div"                        return DIV;

/* Operadores y signos */
"<="                         return LE;
">="                         return GE;
"=="                         return EQ;
"!="                         return NE;
"<"                          return '<';
">"                          return '>';

"and"                        return AND;
"or"                         return OR;
"not"                        return NOT;

/* Booleanos */
"true"                       { yylval.num.tipo = TIPO_LOGICO; yylval.num.b_val = true; return VALOR_LOGICO; }
"false"                      { yylval.num.tipo = TIPO_LOGICO; yylval.num.b_val = false; return VALOR_LOGICO; }

/* Cadenas entre comillas (pueden contener espacios) */
\"([^\"]*)\"             { int len = yyleng - 2; if (len > 19) len = 19; strncpy(yylval.c_cadena, yytext+1, len); yylval.c_cadena[len]= '\0'; return CADENA; }

/* Números */
[0-9]+\.[0-9]*               { yylval.c_real = atof(yytext); return NUMERO; }
[0-9]*\.[0-9]+               { yylval.c_real = atof(yytext); return NUMERO; }
[0-9]+                        { yylval.c_real = atof(yytext); return NUMERO; }

/* Identificadores / nombres / colores */
[A-Za-zñÑ_][A-Za-zñÑ0-9_]*   { strncpy(yylval.c_cadena, yytext, 19); yylval.c_cadena[19] = '\0'; return IDENTIFICADOR; }

\n                             return (yytext[0]);

[\t ]                         ;

"//".*                       { return COMENTARIO; }

.                              return (yytext[0]); /* cualquier otro carácter */
%%