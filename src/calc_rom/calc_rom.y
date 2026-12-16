%{
#include <stdio.h>

int yylex(void);
void yyerror(const char *s);
void error_linea(const char *msg);

int linea = 1;
static int hay_error = 0;   // para no repetir mensajes en la misma linea

static long long sumar(long long a, long long b);
static long long restar(long long a, long long b);
static long long multiplicar(long long a, long long b);
static long long dividir(long long a, long long b);
static long long fact(long long n);
static void imprimir_romano(long long n);
static void terminar_linea(void);
%}

%define api.value.type {long long}

%token NUM MALO

// de menor a mayor precedencia, el factorial es el que mas liga
%left '+' '-'
%left '*' '/'
%precedence '!'

%%

entrada
    : %empty
    | entrada linea
    ;

linea
    : '\n'                  { terminar_linea(); }
    | expr '\n'             {
                              if (!hay_error) {
                                  if ($1 < 1 || $1 > 3999)
                                      error_linea("resultado fuera de 1..3999");
                                  else
                                      imprimir_romano($1);
                              }
                              terminar_linea();
                            }
    // si algo falla se descarta lo que queda de la linea y se sigue con la otra
    | error '\n'            { yyerrok; terminar_linea(); }
    ;

expr
    : expr '+' expr         { $$ = sumar($1, $3); }
    | expr '-' expr         { $$ = restar($1, $3); }
    | expr '*' expr         { $$ = multiplicar($1, $3); }
    | expr '/' expr         { $$ = dividir($1, $3); }
    | expr '!'              { $$ = fact($1); }
    | '(' expr ')'          { $$ = $2; }
    | NUM                   { $$ = $1; }
    ;

%%

void error_linea(const char *msg) {
    if (!hay_error) {
        printf("error (linea %d): %s\n", linea, msg);
        hay_error = 1;
    }
}

void yyerror(const char *s) {
    (void) s;
    error_linea("expresion mal escrita");
}

static void terminar_linea(void) {
    hay_error = 0;
    linea++;
}

// despues de un error el valor ya no importa (no se imprime), se devuelve 0
static long long sumar(long long a, long long b) {
    long long r;
    if (hay_error) return 0;
    if (__builtin_add_overflow(a, b, &r)) { error_linea("desbordamiento"); return 0; }
    return r;
}

static long long restar(long long a, long long b) {
    if (hay_error) return 0;
    if (a < b) { error_linea("resultado negativo"); return 0; }
    return a - b;
}

static long long multiplicar(long long a, long long b) {
    long long r;
    if (hay_error) return 0;
    if (__builtin_mul_overflow(a, b, &r)) { error_linea("desbordamiento"); return 0; }
    return r;
}

static long long dividir(long long a, long long b) {
    if (hay_error) return 0;
    if (b == 0) { error_linea("division por cero"); return 0; }
    return a / b;
}

static long long fact(long long n) {
    long long r = 1;
    if (hay_error) return 0;
    for (long long i = 2; i <= n; i++) {
        if (__builtin_mul_overflow(r, i, &r)) { error_linea("desbordamiento"); return 0; }
    }
    return r;
}

// se va restando el valor mas grande que quepa y se escribe su simbolo
static void imprimir_romano(long long n) {
    static const int valores[] = {1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1};
    static const char *letras[] = {"M", "CM", "D", "CD", "C", "XC", "L", "XL", "X", "IX", "V", "IV", "I"};
    for (int i = 0; i < 13; i++) {
        while (n >= valores[i]) {
            fputs(letras[i], stdout);
            n -= valores[i];
        }
    }
    putchar('\n');
}

int main(void) {
    yyparse();
    return 0;
}
