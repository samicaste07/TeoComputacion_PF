%code requires {
#include <string>

/* Valor semantico de una expresion: el codigo Python traducido junto con
 * su TIPO (int, double o bool) y la PRECEDENCIA Python de su operador
 * principal, que sirve para decidir donde poner parentesis. */
struct Expr {
    std::string code;
    int  tipo;
    int  prec;
    bool lit_int;     /* es un literal entero (17 -> 17.0 si va a un double) */
};

/* Valor semantico de una sentencia: lineas de Python (cada una termina en
 * '\n', sin sangria propia) y si la sentencia es un if (para generar elif). */
struct Stmt {
    std::string code;
    bool es_if;
};
}

%code {
/* cpp2py.y - Analizador sintactico y traductor C++ -> Python.
 * (%code se emite despues de las definiciones de Expr, Stmt y YYSTYPE) */
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cstdarg>
#include <string>
#include <map>
#include <set>
#include <vector>

int yylex(void);
extern int yylineno;
extern char *yytext;
void yyerror(const char *s);

/* ---------------- Tipos ---------------- */
enum { T_INT, T_DOUBLE, T_BOOL };

/* ---------------- Precedencia de Python (de menor a mayor) ---------------- */
enum { P_OR = 1, P_AND, P_NOT, P_CMP, P_ADD, P_MUL, P_NEG, P_ATOM };

/* ---------------- Tabla de simbolos ---------------- */
struct Simbolo {
    int  tipo;
    bool asignada;    /* ya recibio un valor (int x; no asigna) */
    bool visible;     /* false cuando se cierra el bloque donde se declaro */
    int  linea;       /* linea de la declaracion */
};
static std::map<std::string, Simbolo> tabla;
static std::vector<std::vector<std::string>> alcances(1);   /* pila de bloques */
static bool usa_factorial = false;

static void error_semantico(int linea, const char *fmt, ...) {
    va_list ap;
    va_start(ap, fmt);
    fprintf(stderr, "error semántico (línea %d): ", linea);
    vfprintf(stderr, fmt, ap);
    fprintf(stderr, "\n");
    va_end(ap);
    exit(1);
}

static void declarar(const std::string &n, int tipo, bool asignada, int linea) {
    auto it = tabla.find(n);
    if (it != tabla.end())
        error_semantico(linea, "la variable '%s' ya fue declarada en la línea %d",
                        n.c_str(), it->second.linea);
    tabla[n] = Simbolo{tipo, asignada, true, linea};
    alcances.back().push_back(n);
}

static Simbolo &buscar(const std::string &n, int linea) {
    auto it = tabla.find(n);
    if (it == tabla.end() || !it->second.visible)
        error_semantico(linea, "la variable '%s' no está declarada", n.c_str());
    return it->second;
}

static void abrir_alcance()  { alcances.emplace_back(); }
static void cerrar_alcance() {
    for (const std::string &n : alcances.back()) tabla[n].visible = false;
    alcances.pop_back();
}

/* Nombres validos en C++ que en Python son palabras reservadas o funciones
 * que usa la traduccion: se renombran agregando '_'. */
static std::string nombre_py(const std::string &n) {
    static const std::set<std::string> reservadas = {
        "None", "True", "False", "and", "or", "not", "as", "assert", "async",
        "await", "def", "del", "elif", "except", "finally", "from", "global",
        "import", "in", "is", "lambda", "nonlocal", "pass", "raise", "with",
        "yield", "print", "float"
    };
    return reservadas.count(n) ? n + "_" : n;
}

/* ---------------- Construccion de expresiones ---------------- */
static Expr *nueva(const std::string &code, int tipo, int prec, bool lit = false) {
    return new Expr{code, tipo, prec, lit};
}

/* Pone parentesis si el operador principal de e es mas debil que min */
static std::string par(const Expr *e, int min) {
    return e->prec < min ? "(" + e->code + ")" : e->code;
}

/* + - * : resultado double si algun operando es double; si no, int */
static Expr *aritmetica(Expr *a, const char *op, Expr *b, int prec) {
    int tipo = (a->tipo == T_DOUBLE || b->tipo == T_DOUBLE) ? T_DOUBLE : T_INT;
    Expr *r = nueva(par(a, prec) + " " + op + " " + par(b, prec + 1), tipo, prec);
    delete a; delete b;
    return r;
}

/* /: con un double es la division real -> / .
 * Entre enteros es la division entera de C++, que TRUNCA hacia cero (-7/2 = -3),
 * mientras que // de Python redondea hacia ABAJO (-7//2 = -4). Solo difieren si
 * la division no es exacta y los signos son distintos; en ese caso truncar da
 * exactamente 1 mas que redondear hacia abajo:
 *     a / b  ->  a // b + int(a // b * b != a and (a < 0) != (b < 0))
 * Repetir a y b es valido porque las expresiones no tienen efectos secundarios.
 * Si los dos operandos son literales (siempre >= 0) basta con // . */
static Expr *division(Expr *a, Expr *b) {
    Expr *r;
    if (a->tipo == T_DOUBLE || b->tipo == T_DOUBLE) {
        r = nueva(par(a, P_MUL) + " / " + par(b, P_MUL + 1), T_DOUBLE, P_MUL);
    } else if (a->lit_int && b->lit_int) {
        r = nueva(a->code + " // " + b->code, T_INT, P_MUL);
    } else {
        std::string piso = par(a, P_MUL) + " // " + par(b, P_MUL + 1);
        std::string ca = par(a, P_CMP + 1), cb = par(b, P_CMP + 1);
        r = nueva(piso + " + int(" + piso + " * " + par(b, P_MUL + 1) + " != " + ca +
                  " and (" + ca + " < 0) != (" + cb + " < 0))", T_INT, P_ADD);
    }
    delete a; delete b;
    return r;
}

/* Relacionales: en Python a < b < c se encadena, en C++ no; por eso un
 * operando que ya es comparacion va entre parentesis. */
static Expr *comparacion(Expr *a, const char *op, Expr *b) {
    Expr *r = nueva(par(a, P_CMP + 1) + " " + op + " " + par(b, P_CMP + 1), T_BOOL, P_CMP);
    delete a; delete b;
    return r;
}

/* and/or de Python devuelven un operando (5 and 3 == 3), && y || de C++
 * devuelven bool: los operandos que no son bool se convierten con bool(). */
static std::string como_bool(const Expr *e, int min) {
    return e->tipo == T_BOOL ? par(e, min) : "bool(" + e->code + ")";
}

static Expr *logica(Expr *a, const char *op, Expr *b, int prec) {
    Expr *r = nueva(como_bool(a, prec) + " " + op + " " + como_bool(b, prec + 1), T_BOOL, prec);
    delete a; delete b;
    return r;
}

static Expr *menos(Expr *a) {
    std::string s = par(a, P_NEG);
    Expr *r = nueva((s[0] == '-' ? "- " : "-") + s,
                    a->tipo == T_DOUBLE ? T_DOUBLE : T_INT, P_NEG);
    delete a;
    return r;
}

/* ! de C++ es mas fuerte que los relacionales y not de Python es mas debil:
 * el operando de not va siempre entre parentesis (salvo que sea atomico). */
static Expr *negacion(Expr *a) {
    Expr *r = nueva("not " + par(a, P_ATOM), T_BOOL, P_NOT);
    delete a;
    return r;
}

/* Cambio de tipo: una variable int o bool no puede recibir un double (C++ lo
 * convertiria en silencio perdiendo los decimales). Para hacerlo a proposito
 * esta static_cast<long long>(e). */
static void revisar_tipo(const std::string &n, int destino, const Expr *e, int linea) {
    static const char *nombre[] = {"int", "double", "bool"};
    if (e->tipo == T_DOUBLE && destino != T_DOUBLE)
        error_semantico(linea, "cambio de tipo: la variable '%s' es %s y se le asigna un double",
                        n.c_str(), nombre[destino]);
}

/* Convierte e al tipo de la variable que lo recibe (C++ convierte solo;
 * en Python la variable debe conservar el tipo de su primera asignacion). */
static std::string convertir(const Expr *e, int destino) {
    if (e->tipo == destino) return e->code;
    switch (destino) {
    case T_INT:    return "int(" + e->code + ")";
    case T_DOUBLE: return e->lit_int ? e->code + ".0" : "float(" + e->code + ")";
    default:       return "bool(" + e->code + ")";
    }
}

/* ---------------- Sentencias ---------------- */
/* Sangra cada linea 4 espacios; un bloque vacio se traduce como pass */
static std::string cuerpo(const std::string &code) {
    if (code.empty()) return "    pass\n";
    std::string r;
    size_t i = 0;
    while (i < code.size()) {
        size_t j = code.find('\n', i);
        r += "    " + code.substr(i, j - i + 1);
        i = j + 1;
    }
    return r;
}
}

%define parse.error verbose
%locations

%union {
    std::string *str;     /* lexema de identificadores y literales; codigo de sentencias */
    Expr        *e;
    Stmt        *s;
    int          tipo;
}

/* ---------------- Tokens ---------------- */
%token INT "int" DOUBLE "double" BOOL "bool"
%token IF "if" ELSE "else" WHILE "while"
%token COUT "cout" ENDL "endl" RETURN "return" MAIN "main"
%token TRUE "true" FALSE "false" FACTORIAL "factorial"
%token LONGLONG "long long" STATIC_CAST "static_cast"
%token <str> ID "identificador" INT_LIT "entero" DOUBLE_LIT "real" STRING "cadena"
%token SHL "<<" LE "<=" GE ">=" EQ "==" NE "!=" AND "&&" OR "||"

%type <e>    expr
%type <s>    sentencia declaracion asignacion salida condicional lazo bloque
%type <str>  sentencias
%type <tipo> tipo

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
                {
                    if (*$8 != "0")
                        error_semantico(@8.first_line, "main debe terminar con 'return 0;'");
                    if (usa_factorial) printf("from math import factorial\n\n");
                    fputs($6->c_str(), stdout);
                    delete $6; delete $8;
                }
            ;

sentencias  : /* vacio */             { $$ = new std::string(); }
            | sentencias sentencia    { $1->append($2->code); delete $2; $$ = $1; }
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
                {   /* en Python no hay declaraciones: solo se registra el tipo */
                    declarar(*$2, $1, false, @2.first_line);
                    $$ = new Stmt{"", false};
                    delete $2;
                }
            | tipo ID '=' expr ';'
                {
                    revisar_tipo(*$2, $1, $4, @2.first_line);
                    declarar(*$2, $1, true, @2.first_line);
                    $$ = new Stmt{nombre_py(*$2) + " = " + convertir($4, $1) + "\n", false};
                    delete $2; delete $4;
                }
            ;

tipo        : INT       { $$ = T_INT; }
            | DOUBLE    { $$ = T_DOUBLE; }
            | BOOL      { $$ = T_BOOL; }
            | LONGLONG  { $$ = T_INT; }   /* py2cpp traduce int de Python a long long */
            ;

asignacion  : ID '=' expr ';'
                {
                    Simbolo &s = buscar(*$1, @1.first_line);
                    revisar_tipo(*$1, s.tipo, $3, @1.first_line);
                    s.asignada = true;
                    $$ = new Stmt{nombre_py(*$1) + " = " + convertir($3, s.tipo) + "\n", false};
                    delete $1; delete $3;
                }
            ;

salida      : COUT SHL expr SHL ENDL ';'
                {   /* cout << true imprime 1; print(True) imprime True */
                    std::string arg = $3->tipo == T_BOOL ? "int(" + $3->code + ")" : $3->code;
                    $$ = new Stmt{"print(" + arg + ")\n", false};
                    delete $3;
                }
            | COUT SHL STRING SHL ENDL ';'      /* las cadenas solo van en la salida */
                {
                    $$ = new Stmt{"print(" + *$3 + ")\n", false};
                    delete $3;
                }
            | COUT SHL '(' expr '?' STRING ':' STRING ')' SHL ENDL ';'
                {   /* py2cpp imprime un bool como (b ? "True" : "False") */
                    $$ = new Stmt{"print(" + *$6 + " if " + $4->code + " else " + *$8 + ")\n", false};
                    delete $4; delete $6; delete $8;
                }
            ;

condicional : IF '(' expr ')' sentencia                 %prec SIN_ELSE
                {
                    $$ = new Stmt{"if " + $3->code + ":\n" + cuerpo($5->code), true};
                    delete $3; delete $5;
                }
            | IF '(' expr ')' sentencia ELSE sentencia
                {
                    std::string c = "if " + $3->code + ":\n" + cuerpo($5->code);
                    if ($7->es_if)      /* else if -> elif ("el" + "if ...") */
                        c += "el" + $7->code;
                    else
                        c += "else:\n" + cuerpo($7->code);
                    $$ = new Stmt{c, true};
                    delete $3; delete $5; delete $7;
                }
            ;

lazo        : WHILE '(' expr ')' sentencia
                {
                    $$ = new Stmt{"while " + $3->code + ":\n" + cuerpo($5->code), false};
                    delete $3; delete $5;
                }
            ;

bloque      : '{' { abrir_alcance(); } sentencias '}'
                {   /* Python no tiene bloques sueltos: el if/while que lo contiene
                     * le pone la sangria */
                    cerrar_alcance();
                    $$ = new Stmt{*$3, false};
                    delete $3;
                }
            ;

/* ---------------- Expresiones ---------------- */
expr        : expr OR  expr         { $$ = logica($1, "or",  $3, P_OR); }
            | expr AND expr         { $$ = logica($1, "and", $3, P_AND); }
            | expr EQ  expr         { $$ = comparacion($1, "==", $3); }
            | expr NE  expr         { $$ = comparacion($1, "!=", $3); }
            | expr '<' expr         { $$ = comparacion($1, "<",  $3); }
            | expr '>' expr         { $$ = comparacion($1, ">",  $3); }
            | expr LE  expr         { $$ = comparacion($1, "<=", $3); }
            | expr GE  expr         { $$ = comparacion($1, ">=", $3); }
            | expr '+' expr         { $$ = aritmetica($1, "+", $3, P_ADD); }
            | expr '-' expr         { $$ = aritmetica($1, "-", $3, P_ADD); }
            | expr '*' expr         { $$ = aritmetica($1, "*", $3, P_MUL); }
            | expr '/' expr         { $$ = division($1, $3); }
            | '-' expr  %prec UMINUS { $$ = menos($2); }
            | '!' expr              { $$ = negacion($2); }
            | '(' expr ')'          { $$ = $2; }   /* los parentesis se regeneran con par() */
            | FACTORIAL '(' expr ')'
                {
                    if ($3->tipo == T_DOUBLE)
                        error_semantico(@1.first_line, "factorial de un double");
                    usa_factorial = true;
                    $$ = nueva("factorial(" + $3->code + ")", T_INT, P_ATOM);
                    delete $3;
                }
            | STATIC_CAST '<' tipo '>' '(' expr ')'
                {   /* conversion explicita: double -> float(...), long long -> int(...) */
                    if ($6->tipo == $3) $$ = $6;
                    else { $$ = nueva(convertir($6, $3), $3, P_ATOM); delete $6; }
                }
            | ID
                {
                    Simbolo &s = buscar(*$1, @1.first_line);
                    if (!s.asignada)
                        error_semantico(@1.first_line, "la variable '%s' se usa sin asignar",
                                        $1->c_str());
                    $$ = nueva(nombre_py(*$1), s.tipo, P_ATOM);
                    delete $1;
                }
            | INT_LIT               { $$ = nueva(*$1, T_INT, P_ATOM, true); delete $1; }
            | DOUBLE_LIT            { $$ = nueva(*$1, T_DOUBLE, P_ATOM); delete $1; }
            | TRUE                  { $$ = nueva("True",  T_BOOL, P_ATOM); }
            | FALSE                 { $$ = nueva("False", T_BOOL, P_ATOM); }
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
    case LONGLONG: return "LONGLONG"; case STATIC_CAST: return "STATIC_CAST";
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

/* Reemplaza todas las apariciones de 'de' por 'a' en s */
static void reemplazar(std::string &s, const std::string &de, const std::string &a) {
    for (size_t p = s.find(de); p != std::string::npos; p = s.find(de, p + a.size()))
        s.replace(p, de.size(), a);
}

/* Bison genera "syntax error, unexpected X, expecting Y or Z": se traduce */
void yyerror(const char *s) {
    std::string m = s;
    reemplazar(m, "syntax error, unexpected ", "no se esperaba ");
    reemplazar(m, "syntax error", "error de sintaxis");
    reemplazar(m, ", expecting ", ", se esperaba ");
    reemplazar(m, " or ", " o ");
    reemplazar(m, "end of file", "fin de archivo");
    fprintf(stderr, "error sintáctico (línea %d): %s\n", yylineno, m.c_str());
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
