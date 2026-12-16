%{
#include <stdio.h>
#include <string.h>
#include "calc_rom.tab.h"

extern int linea;
void error_linea(const char *msg);

static int valor_romano(const char *s);
static int hubo_texto = 0;
static int fin_emitido = 0;

// ROMANO reconoce del 1 al 3999: miles, centenas, decenas y unidades.
// si una secuencia de letras no calza, la regla [IVXLCDM]+ se la come completa
// (match mas largo), asi IIII da error en vez de leerse como III + I
%}

%option noyywrap nounput noinput

ROMANO      M{0,3}(CM|CD|D?C{0,3})(XC|XL|L?X{0,3})(IX|IV|V?I{0,3})

%%

{ROMANO}        { hubo_texto = 1; yylval = valor_romano(yytext); return NUM; }
[IVXLCDM]+      { hubo_texto = 1; error_linea("numeral mal formado"); return MALO; }
[-+*/!()]       { hubo_texto = 1; return yytext[0]; }
[ \t\r]+        { }
\n              { hubo_texto = 0; return '\n'; }
.               { hubo_texto = 1; error_linea("caracter no valido"); return MALO; }
<<EOF>>         {
                  // por si la ultima linea no termina en salto de linea
                  if (hubo_texto && !fin_emitido) { fin_emitido = 1; return '\n'; }
                  return 0;
                }

%%

static int valor_letra(char c) {
    switch (c) {
        case 'I': return 1;    case 'V': return 5;
        case 'X': return 10;   case 'L': return 50;
        case 'C': return 100;  case 'D': return 500;
        case 'M': return 1000;
    }
    return 0;
}

// si una letra vale menos que la siguiente se resta (IV, XC, CM...)
static int valor_romano(const char *s) {
    int total = 0;
    size_t n = strlen(s);
    for (size_t i = 0; i < n; i++) {
        int v = valor_letra(s[i]);
        if (i + 1 < n && v < valor_letra(s[i + 1])) total -= v;
        else total += v;
    }
    return total;
}
