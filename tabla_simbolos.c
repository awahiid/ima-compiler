#include "tabla_simbolos.h"
#include <iomanip>

map<string, Numero> tablaSimbolos;

void insertarVar (const string &id, const Numero &valor) {
    tablaSimbolos[id] = valor;
}

bool existeVar(const string &id) {
    return tablaSimbolos.find(id) != tablaSimbolos.end();
}

Numero obtenerVar(const string &id) {
    return tablaSimbolos[id];
}

void actualizarVar(const string &id, const Numero &valor) {
    tablaSimbolos[id] = valor;
}

void volcarTabla(FILE *out) {
    fprintf(out, "\nTabla de símbolos:\n");
    for(auto &par : tablaSimbolos) {
        fprintf(out, "Variable: %s\tTipo: ", par.first.c_str());
        if(par.second.tipo == TIPO_ENTERO)
            fprintf(out, "entero\tValor: %d\n", par.second.i_val);
        else if(par.second.tipo == TIPO_REAL)
            fprintf(out, "real\tValor: %.2f\n", par.second.f_val);
        else
            fprintf(out, "lógico\tValor: %s\n", par.second.b_val ? "true" : "false");
    }
}