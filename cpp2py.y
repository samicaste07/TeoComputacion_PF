%code requires {
#include <string>
}

%{
/* cpp2py.y - Analizador sintactico del traductor C++ -> Python.
 * PASO 2: gramatica completa del subconjunto (solo reconoce; la
 * traduccion se agrega en el paso 3). */
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>

int yylex(void);
extern int yylineno;
extern char *yytext;
void yyerror(const char *s);
%}

%define parse.error verbose

%union {
    std::string *str;     /* texto de identificadores y literales */
}

/* ---------------- Tokens ---------------- */
%token INT "int" DOUBLE "double" BOOL "bool"
%token IF "if" ELSE "else" WHILE "while"
%token COUT "cout" ENDL "endl" RETURN "return" MAIN "main"
%token TRUE "true" FALSE "false" FACTORIAL "factorial"
%token <str> ID "identificador" INT_LIT "entero" DOUBLE_LIT "real" STRING "cadena"
%token SHL "<<" LE "<=" GE ">=" EQ "==" NE "!=" AND "&&" OR "||"

/* ---------------- Precedencia (de menor a mayor) ----------------
 * Else colgante: SIN_ELSE < ELSE. Ante "if (c) S . else", la regla
 * del if sin else tiene precedencia SIN_ELSE y el token ELSE es mayor,
 * asi que Bison elige SHIFT: el else se une al if mas cercano. */
%nonassoc SIN_ELSE
%nonassoc ELSE

%left OR
%left AND
%left EQ NE
%left '<' '>' LE GE
%left '+' '-'
%left '*' '/'
%right '!' UMINUS       /* operadores unarios: la mayor precedencia */

%%

/* ---------------- Esqueleto fijo de C++ ---------------- */
programa    : INT MAIN '(' ')' '{' sentencias RETURN INT_LIT ';' '}'
            ;

sentencias  : /* vacio */
            | sentencias sentencia
            ;

/* ---------------- Sentencias ---------------- */
sentencia   : declaracion
            | asignacion
            | salida
            | condicional
            | lazo
            | bloque
            ;

declaracion : tipo ID ';'
            | tipo ID '=' expr ';'
            ;

tipo        : INT
            | DOUBLE
            | BOOL
            ;

asignacion  : ID '=' expr ';'
            ;

salida      : COUT SHL expr SHL ENDL ';'
            | COUT SHL STRING SHL ENDL ';'      /* las cadenas solo van en la salida */
            ;

condicional : IF '(' expr ')' sentencia                 %prec SIN_ELSE
            | IF '(' expr ')' sentencia ELSE sentencia
            ;

lazo        : WHILE '(' expr ')' sentencia
            ;

bloque      : '{' sentencias '}'
            ;

/* ---------------- Expresiones ---------------- */
expr        : expr OR  expr
            | expr AND expr
            | expr EQ  expr
            | expr NE  expr
            | expr '<' expr
            | expr '>' expr
            | expr LE  expr
            | expr GE  expr
            | expr '+' expr
            | expr '-' expr
            | expr '*' expr
            | expr '/' expr
            | '-' expr              %prec UMINUS
            | '!' expr
            | '(' expr ')'
            | FACTORIAL '(' expr ')'
            | ID
            | INT_LIT
            | DOUBLE_LIT
            | TRUE
            | FALSE
            ;

%%

/* Nombre legible de cada token, para el modo -t */
static const char *nombre_token(int t) {
    static char buf[8];
    switch (t) {
    case INT: return "INT";          case DOUBLE: return "DOUBLE";
    case BOOL: return "BOOL";        case IF: return "IF";
    case ELSE: return "ELSE";        case WHILE: return "WHILE";
    case COUT: return "COUT";        case ENDL: return "ENDL";
    case RETURN: return "RETURN";    case MAIN: return "MAIN";
    case TRUE: return "TRUE";        case FALSE: return "FALSE";
    case FACTORIAL: return "FACTORIAL";
    case ID: return "ID";            case INT_LIT: return "INT_LIT";
    case DOUBLE_LIT: return "DOUBLE_LIT";
    case STRING: return "STRING";
    case SHL: return "SHL";          case LE: return "LE";
    case GE: return "GE";            case EQ: return "EQ";
    case NE: return "NE";            case AND: return "AND";
    case OR: return "OR";
    default: snprintf(buf, sizeof buf, "'%c'", t); return buf;
    }
}

void yyerror(const char *s) {
    fprintf(stderr, "error sintáctico (línea %d): %s\n", yylineno, s);
    exit(1);
}

int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "-t") == 0) {      /* ./cpp2py -t < prog.cpp */
        int t;
        while ((t = yylex()) != 0) {
            printf("%4d  %-11s %s\n", yylineno, nombre_token(t), yytext);
            if (t == ID || t == INT_LIT || t == DOUBLE_LIT || t == STRING)
                delete yylval.str;
        }
        return 0;
    }
    int r = yyparse();
    if (r == 0) printf("sintaxis correcta\n");          /* temporal: paso 2 */
    return r;
}
