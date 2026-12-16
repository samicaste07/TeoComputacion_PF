%{
#include <stdlib.h>
#include <string.h>
#include "py2cpp.tab.h"

void error_en(int linea, const char *formato, ...);

int linea = 1;
int linea_token = 1;

// pila con la columna de cada bloque abierto, pila[0] = 0 es el nivel de afuera
#define MAX_NIVELES 200
static int pila[MAX_NIVELES] = {0};
static int tope = 0;
static int dedents_pendientes = 0;  // cuando se cierran varios bloques de una vez
static int parentesis = 0;          // dentro de ( ) el salto de linea no cuenta
static int linea_con_tokens = 0;
static int comenzar = 1;

static int token(int t);
static int procesar_sangria(int columna);
static int ancho_sangria(const char *s);
static char *cadena_cpp(const char *s);
%}

%option noyywrap nounput noinput
%x INICIO

DIG     [0-9]
EXP     [eE][+-]?{DIG}+

%%

%{
    // en el estado INICIO se mide la sangria de la linea antes de leer tokens.
    // los DEDENT pendientes se devuelven de a uno en cada llamada
    if (comenzar) { comenzar = 0; BEGIN(INICIO); }
    if (dedents_pendientes > 0) { dedents_pendientes--; return token(DEDENT); }
%}

<INICIO>[ \t]*(#[^\n]*)?\r?\n   { linea++; }
<INICIO>[ \t]+                  { int t = procesar_sangria(ancho_sangria(yytext)); if (t) return token(t); }
<INICIO>.                       { yyless(0); int t = procesar_sangria(0); if (t) return token(t); }

"#"[^\n]*               { }
[ \t\r]+                { }
\\\r?\n                 { linea++; }
\n                      {
                          if (parentesis > 0) { linea++; }
                          else {
                              // termina la sentencia, la siguiente linea empieza midiendo sangria
                              int t = token(NEWLINE);
                              linea_con_tokens = 0;
                              linea++;
                              BEGIN(INICIO);
                              return t;
                          }
                        }

"if"                    { return token(IF); }
"elif"                  { return token(ELIF); }
"else"                  { return token(ELSE); }
"while"                 { return token(WHILE); }
"print"                 { return token(PRINT); }
"pass"                  { return token(PASS); }
"from"                  { return token(FROM); }
"import"                { return token(IMPORT); }
"and"                   { return token(AND); }
"or"                    { return token(OR); }
"not"                   { return token(NOT); }
"True"                  { yylval.cod = strdup("true");  return token(TRUE); }
"False"                 { yylval.cod = strdup("false"); return token(FALSE); }
"factorial"             { return token(FACTORIAL); }
"int"                   { return token(CONV_INT); }
"float"                 { return token(CONV_FLOAT); }
"bool"                  { return token(CONV_BOOL); }

{DIG}+                                  { yylval.cod = strdup(yytext); return token(ENTERO); }
{DIG}+"."{DIG}*{EXP}?|"."{DIG}+{EXP}?|{DIG}+{EXP}   { yylval.cod = strdup(yytext); return token(REAL); }
\"([^"\\\n]|\\.)*\"|'([^'\\\n]|\\.)*'   { yylval.cod = cadena_cpp(yytext); return token(CADENA); }
[A-Za-z_][A-Za-z0-9_]*                  { yylval.cod = strdup(yytext); return token(ID); }

"=="                    { return token(EQ); }
"!="                    { return token(NE); }
"<="                    { return token(LE); }
">="                    { return token(GE); }
"//"                    { return token(DIVENTERA); }
"("                     { parentesis++; return token('('); }
")"                     { if (parentesis > 0) parentesis--; return token(')'); }
[-+*/<>:=]              { return token(yytext[0]); }

\"|'                    { error_en(linea, "cadena sin cerrar"); }
.                       { error_en(linea, "caracter no valido '%s'", yytext); }

<<EOF>>                 {
                          // si el archivo no termina en salto de linea igual se cierra la sentencia
                          if (linea_con_tokens) {
                              linea_con_tokens = 0;
                              linea = linea_token;
                              return token(NEWLINE);
                          }
                          // y se cierran los bloques que hayan quedado abiertos
                          if (tope > 0) { tope--; return token(DEDENT); }
                          return 0;
                        }

%%

static int token(int t) {
    yylval.linea = linea;
    yylval.nivel = tope;
    linea_token = linea;
    if (t != NEWLINE && t != INDENT && t != DEDENT) linea_con_tokens = 1;
    return t;
}

// un tab avanza hasta el siguiente multiplo de 8
static int ancho_sangria(const char *s) {
    int col = 0;
    for (; *s; s++) col = (*s == '\t') ? (col / 8 + 1) * 8 : col + 1;
    return col;
}

static int procesar_sangria(int columna) {
    BEGIN(INITIAL);
    // mas adentro que el tope: se abre un bloque
    if (columna > pila[tope]) {
        if (tope + 1 >= MAX_NIVELES) error_en(linea, "demasiados niveles de sangria");
        pila[++tope] = columna;
        return INDENT;
    }
    // mas afuera: se desapila hasta llegar al nivel de la linea.
    // si no coincide con ninguno abierto la sangria esta mal
    if (columna < pila[tope]) {
        int cerrados = 0;
        while (tope > 0 && columna < pila[tope]) { tope--; cerrados++; }
        if (columna != pila[tope])
            error_en(linea, "la sangria no coincide con ningun bloque abierto");
        dedents_pendientes = cerrados - 1;
        return DEDENT;
    }
    return 0;
}

// python acepta 'texto' pero en c++ eso seria un char, se pasa a "texto"
static char *cadena_cpp(const char *s) {
    size_t n = strlen(s);
    char *r = malloc(2 * n + 1), *p = r;
    *p++ = '"';
    for (size_t i = 1; i + 1 < n; i++) {
        if (s[i] == '\\') {
            *p++ = s[i++];
            *p++ = s[i];
        } else {
            if (s[i] == '"') *p++ = '\\';
            *p++ = s[i];
        }
    }
    *p++ = '"';
    *p = '\0';
    return r;
}
