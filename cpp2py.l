%{
/* cpp2py.l - Analizador lexico del subconjunto de C++ (traductor C++ -> Python) */
#include <cstdio>
#include <cstdlib>
#include <string>
#include "cpp2py.tab.hpp"

static int linea_comentario = 0;   /* linea donde empezo un comentario de bloque */

/* Cada token guarda su numero de linea en yylloc (@n en el parser) */
#define YY_USER_ACTION  yylloc.first_line = yylloc.last_line = yylineno;

static void error_lexico(const char *msg, const char *lexema) {
    fprintf(stderr, "error léxico (línea %d): %s '%s'\n", yylineno, msg, lexema);
    exit(1);
}
%}

%option noyywrap nounput noinput yylineno
%x COMENTARIO

DIGITO   [0-9]
LETRA    [A-Za-z_]
EXP      [eE][+-]?{DIGITO}+

%%

 /* ---- Lineas que el traductor ignora ---- */
^[ \t]*#[^\n]*                                  { /* #include ... */ }
"using"[ \t]+"namespace"[ \t]+"std"[ \t]*";"    { /* using namespace std; */ }

 /* ---- Comentarios ---- */
"//"[^\n]*                  { /* comentario de linea */ }
"/*"                        { linea_comentario = yylineno; BEGIN(COMENTARIO); }
<COMENTARIO>"*/"            { BEGIN(INITIAL); }
<COMENTARIO>\n              { /* yylineno cuenta la linea */ }
<COMENTARIO>.               { }
<COMENTARIO><<EOF>>         { fprintf(stderr, "error léxico (línea %d): comentario /* sin cerrar\n",
                                      linea_comentario);
                              exit(1); }

 /* ---- Palabras reservadas ---- */
"int"           { return INT; }
"double"        { return DOUBLE; }
"bool"          { return BOOL; }
"if"            { return IF; }
"else"          { return ELSE; }
"while"         { return WHILE; }
"cout"          { return COUT; }
"endl"          { return ENDL; }
"return"        { return RETURN; }
"main"          { return MAIN; }
"true"          { return TRUE; }
"false"         { return FALSE; }
"factorial"     { return FACTORIAL; }
 /* long long y static_cast los genera py2cpp: se aceptan para la ida y vuelta */
"long"[ \t]+"long"  { return LONGLONG; }
"static_cast"   { return STATIC_CAST; }

 /* ---- Identificadores ---- */
{LETRA}({LETRA}|{DIGITO})*      { yylval.str = new std::string(yytext); return ID; }

 /* ---- Literales numericos ---- */
{DIGITO}+"."{DIGITO}*{EXP}?     |
"."{DIGITO}+{EXP}?              |
{DIGITO}+{EXP}                  { yylval.str = new std::string(yytext); return DOUBLE_LIT; }

{DIGITO}+       {
                    if (yytext[0] == '0' && yyleng > 1) {
                        /* En C++ 017 es octal (= 15); en Python 017 es un error. */
                        for (int i = 1; i < yyleng; i++)
                            if (yytext[i] > '7') error_lexico("literal octal inválido", yytext);
                        yylval.str = new std::string(std::to_string(strtoll(yytext, NULL, 8)));
                    } else {
                        yylval.str = new std::string(yytext);
                    }
                    return INT_LIT;
                }

 /* ---- Cadenas (solo aparecen en cout) ---- */
\"([^\\\"\n]|\\.)*\"            { yylval.str = new std::string(yytext); return STRING; }
\"([^\\\"\n]|\\.)*              { error_lexico("cadena sin cerrar", yytext); }

 /* ---- Operadores de dos caracteres ---- */
"<<"            { return SHL; }
"<="            { return LE; }
">="            { return GE; }
"=="            { return EQ; }
"!="            { return NE; }
"&&"            { return AND; }
"||"            { return OR; }

 /* ---- Operadores y signos de un caracter ---- */
[-+*/<>=!(){};?:]  { return yytext[0]; }

 /* ---- Espacios y errores ---- */
[ \t\r\n]+      { }
.               { error_lexico("carácter inesperado", yytext); }

%%
