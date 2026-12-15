%{
#include <stdlib.h>
#include <errno.h>
#include "calc_bin.tab.h"
extern int bad_char;          /* lo define calc_bin.y */
extern void marcar_ovf(void); /* lo define calc_bin.y */
%}

%option noyywrap nounput noinput

%%
[01]+       { errno = 0;
              yylval.val = strtoull(yytext, NULL, 2);
              if (errno == ERANGE) marcar_ovf();      /* numero de mas de 64 bits */
              return NUM; }
[ \t\r]+    { /* ignorar espacios */ }
\n          { return '\n'; }
[-+*/()!]   { return yytext[0]; }
.           { bad_char = yytext[0]; return BADCHAR; }
<<EOF>>     { static int fin = 0;
              if (!fin) { fin = 1; return '\n'; }  /* por si la ultima linea no tiene \n */
              return 0; }
%%
