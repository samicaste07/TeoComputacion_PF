%code requires {
#include <string>
}

%{
/* cpp2py.y - Analizador sintactico del traductor C++ -> Python.
 * PASO 1: solo declara los tokens y permite ver la salida del lexico (-t).
 * La gramatica se completa en el paso 2. */
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>

int yylex(void);
extern int yylineno;
extern char *yytext;
void yyerror(const char *s);
%}

%union {
    std::string *str;     /* texto de identificadores y literales */
}

/* Palabras reservadas */
%token INT DOUBLE BOOL IF ELSE WHILE COUT ENDL RETURN MAIN TRUE FALSE FACTORIAL
/* Tokens con lexema */
%token <str> ID INT_LIT DOUBLE_LIT STRING
/* Operadores de dos caracteres */
%token SHL LE GE EQ NE AND OR

%%

programa : /* se completa en el paso 2 (gramatica) */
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
    fprintf(stderr, "error sintáctico (línea %d): %s cerca de '%s'\n", yylineno, s, yytext);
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
    return yyparse();
}
