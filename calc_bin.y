%{
#include <stdio.h>
#include <limits.h>

int yylex(void);
void yyerror(const char *s);

int num_linea = 1;  /* linea actual de la entrada            */
int bad_char  = 0;  /* != 0 si hubo un caracter invalido      */
int err       = 0;  /* primer error semantico de la linea     */

enum { OK = 0, ERR_NEG, ERR_DIV0, ERR_OVF };

static void marcar(int e) { if (!err) err = e; }   /* guarda solo el primero */
void marcar_ovf(void) { marcar(ERR_OVF); }         /* usado por el lexico */

static void fin_linea(void) { err = 0; bad_char = 0; num_linea++; }

static void imprimir_bin(unsigned long long v) {
    char buf[65]; int i = 64; buf[i] = '\0';
    if (v == 0) { puts("0"); return; }
    while (v) { buf[--i] = '0' + (v & 1); v >>= 1; }
    puts(&buf[i]);
}

static unsigned long long fact(unsigned long long n) {
    unsigned long long r = 1;
    for (unsigned long long i = 2; i <= n; i++) {
        if (r > ULLONG_MAX / i) { marcar(ERR_OVF); return 0; }
        r *= i;
    }
    return r;
}
%}

%union { unsigned long long val; }

%token <val> NUM
%token BADCHAR
%type  <val> expr

/* de menor a mayor precedencia */
%left '+' '-'
%left '*' '/'
%left '!'            /* factorial posfijo: la mayor */

%%
input : /* vacio */
      | input line
      ;

line  : '\n'        { fin_linea(); }               /* linea vacia: no imprime */
      | expr '\n'   {
            switch (err) {
            case OK:       imprimir_bin($1); break;
            case ERR_NEG:  printf("error (línea %d): resultado negativo\n", num_linea); break;
            case ERR_DIV0: printf("error (línea %d): división por cero\n", num_linea); break;
            case ERR_OVF:  printf("error (línea %d): desbordamiento\n", num_linea); break;
            }
            fin_linea();
        }
      | error '\n'  {                               /* recuperacion de errores */
            if (bad_char)
                printf("error (línea %d): carácter inválido '%c'\n", num_linea, bad_char);
            else
                printf("error (línea %d): error de sintaxis\n", num_linea);
            yyerrok;
            fin_linea();
        }
      ;

expr  : expr '+' expr { if ($1 > ULLONG_MAX - $3) marcar(ERR_OVF); $$ = $1 + $3; }
      | expr '-' expr { if ($1 < $3) { marcar(ERR_NEG); $$ = 0; } else $$ = $1 - $3; }
      | expr '*' expr { if ($3 && $1 > ULLONG_MAX / $3) marcar(ERR_OVF); $$ = $1 * $3; }
      | expr '/' expr { if ($3 == 0) { marcar(ERR_DIV0); $$ = 0; } else $$ = $1 / $3; }
      | expr '!'      { $$ = fact($1); }
      | '(' expr ')'  { $$ = $2; }
      | NUM           { $$ = $1; }
      ;
%%

void yyerror(const char *s) { (void)s; /* el mensaje se imprime en la regla error */ }

int main(void) { return yyparse(); }
