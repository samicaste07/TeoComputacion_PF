%code top {
#define __USE_MINGW_ANSI_STDIO 1
}

%code requires {
enum Tipo { T_NINGUNO, T_INT, T_FLOAT, T_BOOL, T_STR };

// valor semantico de cada simbolo
typedef struct {
    char *cod;      // codigo c++ ya traducido (en un ID, el nombre)
    int tipo;       // tipo de la expresion
    int prec;       // precedencia en c++, para saber si van parentesis
    int linea;
    int nivel;      // cuantos bloques hay abiertos (0 = fuera de todo if/while)
} Atributo;
}

%code {
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>

int yylex(void);
void yyerror(const char *s);
void error_en(int linea, const char *formato, ...);
extern int linea_token;

// precedencias de c++, mientras mas alto mas liga
enum {
    P_TERNARIO = 20, P_OR = 30, P_AND = 40, P_IGUALDAD = 50, P_RELACIONAL = 60,
    P_DESPLAZ = 65,
    P_SUMA = 70, P_PRODUCTO = 80, P_UNARIO = 90, P_PRIMARIO = 100
};

typedef struct {
    char *nombre;
    int tipo;
} Simbolo;

static Simbolo simbolos[1000];
static int num_simbolos = 0;
static char *declaraciones_previas = "";  // variables que nacen dentro de un if/while
static int importo_factorial = 0;
static char *cuerpo_programa = "";        // se imprime al final solo si no hubo errores

static char *fmt(const char *formato, ...);
static Simbolo *buscar(const char *nombre);
static const char *nombre_cpp(const char *nombre);
static const char *tipo_cpp(int tipo);
static const char *tipo_py(int tipo);
static char *envolver(Atributo e, int prec_minima);
static char *indentar(const char *codigo);
static Atributo expresion(char *cod, int tipo, int prec, int linea);
static Atributo aritmetica(Atributo a, const char *op, Atributo b, int prec);
static Atributo division_real(Atributo a, Atributo b);
static Atributo division_entera(Atributo a, Atributo b);
static Atributo comparacion(Atributo a, const char *op, Atributo b, int prec);
static Atributo logica(Atributo a, const char *op, Atributo b, int prec);
static Atributo negacion(Atributo a, int linea);
static Atributo menos_unario(Atributo a, int linea);
static Atributo conversion(int tipo, Atributo a, int linea);
static char *asignacion(Atributo id, Atributo e);
static char *impresion(Atributo e);
static void no_cadena(Atributo e, const char *donde);
static void escribir_programa(const char *cuerpo);
}

%define api.value.type {Atributo}
%define parse.error custom

%token YYEOF 0 "fin del archivo"
%token NEWLINE "fin de linea"
%token INDENT "aumento de sangria"
%token DEDENT "disminucion de sangria"
%token IF "'if'" ELIF "'elif'" ELSE "'else'" WHILE "'while'"
%token PRINT "'print'" PASS "'pass'" FROM "'from'" IMPORT "'import'"
%token AND "'and'" OR "'or'" NOT "'not'" TRUE "'True'" FALSE "'False'"
%token FACTORIAL "'factorial'" CONV_INT "'int'" CONV_FLOAT "'float'" CONV_BOOL "'bool'"
%token ID "identificador" ENTERO "entero" REAL "real" CADENA "cadena"
%token EQ "'=='" NE "'!='" LE "'<='" GE "'>='" DIVENTERA "'//'"

// precedencia de python de menor a mayor. las comparaciones son nonassoc
// porque no soportamos encadenarlas (1 < x < 3)
%left OR
%left AND
%precedence NOT
%nonassoc '<' '>' LE GE EQ NE
%left '+' '-'
%left '*' '/' DIVENTERA
%precedence MENOS_UNARIO

%%

programa
    : importacion sentencias        { cuerpo_programa = $2.cod; }
    ;

importacion
    : %empty
    | FROM ID IMPORT FACTORIAL NEWLINE
                                    {
                                      if (strcmp($2.cod, "math") != 0)
                                          error_en($2.linea, "solo se puede importar factorial desde math");
                                      importo_factorial = 1;
                                    }
    ;

sentencias
    : %empty                        { $$.cod = ""; }
    | sentencias sentencia          { $$.cod = fmt("%s%s", $1.cod, $2.cod); }
    ;

sentencias_no_vacia
    : sentencia
    | sentencias_no_vacia sentencia { $$.cod = fmt("%s%s", $1.cod, $2.cod); }
    ;

sentencia
    : simple NEWLINE                { $$ = $1; }
    | condicional
    | lazo
    ;

simple
    : ID '=' expr                   { $$.cod = asignacion($1, $3); }
    | PRINT '(' expr ')'            { $$.cod = impresion($3); }
    | PASS                          { $$.cod = ""; }
    ;

// INDENT y DEDENT cumplen el papel de las llaves de c++
bloque
    : NEWLINE INDENT sentencias_no_vacia DEDENT
                                    { $$.cod = indentar($3.cod); }
    ;

condicional
    : IF expr ':' bloque resto_if   {
                                      no_cadena($2, "una condicion");
                                      $$.cod = fmt("if (%s) {\n%s}%s\n", $2.cod, $4.cod, $5.cod);
                                    }
    ;

resto_if
    : %empty                        { $$.cod = ""; }
    | ELIF expr ':' bloque resto_if {
                                      no_cadena($2, "una condicion");
                                      $$.cod = fmt(" else if (%s) {\n%s}%s", $2.cod, $4.cod, $5.cod);
                                    }
    | ELSE ':' bloque               { $$.cod = fmt(" else {\n%s}", $3.cod); }
    ;

lazo
    : WHILE expr ':' bloque         {
                                      no_cadena($2, "una condicion");
                                      $$.cod = fmt("while (%s) {\n%s}\n", $2.cod, $4.cod);
                                    }
    ;

expr
    : expr OR expr                  { $$ = logica($1, "||", $3, P_OR); }
    | expr AND expr                 { $$ = logica($1, "&&", $3, P_AND); }
    | NOT expr                      { $$ = negacion($2, $1.linea); }
    | expr '<' expr                 { $$ = comparacion($1, "<",  $3, P_RELACIONAL); }
    | expr '>' expr                 { $$ = comparacion($1, ">",  $3, P_RELACIONAL); }
    | expr LE expr                  { $$ = comparacion($1, "<=", $3, P_RELACIONAL); }
    | expr GE expr                  { $$ = comparacion($1, ">=", $3, P_RELACIONAL); }
    | expr EQ expr                  { $$ = comparacion($1, "==", $3, P_IGUALDAD); }
    | expr NE expr                  { $$ = comparacion($1, "!=", $3, P_IGUALDAD); }
    | expr '+' expr                 { $$ = aritmetica($1, "+", $3, P_SUMA); }
    | expr '-' expr                 { $$ = aritmetica($1, "-", $3, P_SUMA); }
    | expr '*' expr                 { $$ = aritmetica($1, "*", $3, P_PRODUCTO); }
    | expr '/' expr                 { $$ = division_real($1, $3); }
    | expr DIVENTERA expr           { $$ = division_entera($1, $3); }
    | '-' expr %prec MENOS_UNARIO   { $$ = menos_unario($2, $1.linea); }
    | '(' expr ')'                  { $$ = $2; }
    | atomo
    ;

atomo
    : ENTERO                        { $$ = expresion($1.cod, T_INT, P_PRIMARIO, $1.linea); }
    | REAL                          { $$ = expresion($1.cod, T_FLOAT, P_PRIMARIO, $1.linea); }
    | CADENA                        { $$ = expresion($1.cod, T_STR, P_PRIMARIO, $1.linea); }
    | TRUE                          { $$ = expresion($1.cod, T_BOOL, P_PRIMARIO, $1.linea); }
    | FALSE                         { $$ = expresion($1.cod, T_BOOL, P_PRIMARIO, $1.linea); }
    | ID                            {
                                      Simbolo *s = buscar($1.cod);
                                      if (!s) error_en($1.linea, "variable '%s' usada sin asignar", $1.cod);
                                      $$ = expresion((char *) nombre_cpp($1.cod), s->tipo, P_PRIMARIO, $1.linea);
                                    }
    | FACTORIAL '(' expr ')'        {
                                      if (!importo_factorial)
                                          error_en($1.linea, "factorial se usa sin 'from math import factorial'");
                                      if ($3.tipo != T_INT && $3.tipo != T_BOOL)
                                          error_en($1.linea, "factorial de un %s (debe ser int)", tipo_py($3.tipo));
                                      $$ = expresion(fmt("factorial(%s)", $3.cod), T_INT, P_PRIMARIO, $1.linea);
                                    }
    | CONV_INT '(' expr ')'         { $$ = conversion(T_INT, $3, $1.linea); }
    | CONV_FLOAT '(' expr ')'       { $$ = conversion(T_FLOAT, $3, $1.linea); }
    | CONV_BOOL '(' expr ')'        { $$ = conversion(T_BOOL, $3, $1.linea); }
    ;

%%

void error_en(int linea, const char *formato, ...) {
    va_list args;
    printf("error (linea %d): ", linea);
    va_start(args, formato);
    vprintf(formato, args);
    va_end(args);
    printf("\n");
    exit(1);
}

void yyerror(const char *s) {
    error_en(linea_token, "%s", s);
}

// mensaje de sintaxis en espanol, con lo que se esperaba si son pocas opciones
static int yyreport_syntax_error(const yypcontext_t *ctx) {
    yysymbol_kind_t t = yypcontext_token(ctx);
    yysymbol_kind_t esperados[4];
    int n = yypcontext_expected_tokens(ctx, esperados, 4);
    char *lista = "";
    for (int i = 0; i < n; i++)
        lista = fmt("%s%s%s", lista, i ? " o " : " (se esperaba ", yysymbol_name(esperados[i]));
    if (n > 0) lista = fmt("%s)", lista);
    if (t == YYSYMBOL_YYEOF)
        error_en(linea_token, "error de sintaxis: el programa termina antes de tiempo%s", lista);
    error_en(linea_token, "error de sintaxis: no se esperaba %s%s", yysymbol_name(t), lista);
    return 0;
}

// como sprintf pero reserva la memoria
static char *fmt(const char *formato, ...) {
    va_list args;
    va_start(args, formato);
    int n = vsnprintf(NULL, 0, formato, args);
    va_end(args);
    char *r = malloc(n + 1);
    va_start(args, formato);
    vsnprintf(r, n + 1, formato, args);
    va_end(args);
    return r;
}

static Simbolo *buscar(const char *nombre) {
    for (int i = 0; i < num_simbolos; i++)
        if (strcmp(simbolos[i].nombre, nombre) == 0) return &simbolos[i];
    return NULL;
}

// en python se puede tener una variable llamada double o cout, en c++ no.
// a esas se les agrega un _ al final
static const char *nombre_cpp(const char *nombre) {
    static const char *reservadas[] = {
        "alignas", "alignof", "and_eq", "asm", "auto", "bitand", "bitor", "break",
        "case", "catch", "char", "class", "compl", "const", "constexpr", "continue",
        "decltype", "default", "delete", "do", "double", "dynamic_cast", "endl",
        "enum", "explicit", "export", "extern", "false", "for", "friend", "goto",
        "inline", "long", "main", "mutable", "namespace", "new", "noexcept",
        "not_eq", "nullptr", "operator", "or_eq", "private", "protected", "public",
        "register", "return", "short", "signed", "sizeof", "static", "std",
        "struct", "switch", "template", "this", "throw", "true", "try", "typedef",
        "typeid", "typename", "union", "unsigned", "using", "virtual", "void",
        "volatile", "wchar_t", "xor", "xor_eq", "cout", "cin", "cerr", NULL
    };
    for (int i = 0; reservadas[i]; i++)
        if (strcmp(nombre, reservadas[i]) == 0) return fmt("%s_", nombre);
    return nombre;
}

static const char *tipo_cpp(int tipo) {
    switch (tipo) {
        case T_INT:   return "long long";   // lo mas parecido al int de python
        case T_FLOAT: return "double";
        case T_BOOL:  return "bool";
    }
    return "?";
}

static const char *tipo_py(int tipo) {
    switch (tipo) {
        case T_INT:   return "int";
        case T_FLOAT: return "float";
        case T_BOOL:  return "bool";
        case T_STR:   return "cadena";
    }
    return "?";
}

// pone parentesis solo si la expresion liga menos de lo que necesita el contexto
static char *envolver(Atributo e, int prec_minima) {
    return e.prec < prec_minima ? fmt("(%s)", e.cod) : e.cod;
}

static char *indentar(const char *codigo) {
    size_t lineas = 0;
    for (const char *p = codigo; *p; p++) if (*p == '\n') lineas++;
    char *r = malloc(strlen(codigo) + 4 * lineas + 1), *q = r;
    int inicio = 1;
    for (const char *p = codigo; *p; p++) {
        if (inicio) { memcpy(q, "    ", 4); q += 4; inicio = 0; }
        *q++ = *p;
        if (*p == '\n') inicio = 1;
    }
    *q = '\0';
    return r;
}

static Atributo expresion(char *cod, int tipo, int prec, int linea) {
    Atributo r;
    r.cod = cod; r.tipo = tipo; r.prec = prec; r.linea = linea; r.nivel = 0;
    return r;
}

static void no_cadena(Atributo e, const char *donde) {
    if (e.tipo == T_STR)
        error_en(e.linea, "una cadena no puede usarse en %s (solo dentro de print)", donde);
}

static char *binario(Atributo a, const char *op, Atributo b, int prec) {
    return fmt("%s %s %s", envolver(a, prec), op, envolver(b, prec + 1));
}

static Atributo aritmetica(Atributo a, const char *op, Atributo b, int prec) {
    no_cadena(a, "una operacion aritmetica");
    no_cadena(b, "una operacion aritmetica");
    int tipo = (a.tipo == T_FLOAT || b.tipo == T_FLOAT) ? T_FLOAT : T_INT;
    return expresion(binario(a, op, b, prec), tipo, prec, a.linea);
}

// en python / siempre da float, en c++ int/int seria division entera
static Atributo division_real(Atributo a, Atributo b) {
    no_cadena(a, "una operacion aritmetica");
    no_cadena(b, "una operacion aritmetica");
    if (a.tipo != T_FLOAT && b.tipo != T_FLOAT)
        a = expresion(fmt("static_cast<double>(%s)", a.cod), T_FLOAT, P_PRIMARIO, a.linea);
    return expresion(binario(a, "/", b, P_PRODUCTO), T_FLOAT, P_PRODUCTO, a.linea);
}

// literal entero (siempre >= 0 en el codigo generado)
static int es_literal_entero(Atributo e) {
    if (e.prec != P_PRIMARIO || !*e.cod) return 0;
    for (const char *p = e.cod; *p; p++) if (*p < '0' || *p > '9') return 0;
    return 1;
}

// el // de python redondea hacia ABAJO (-7 // 2 = -4) y el / entero de c++
// trunca hacia cero (-7 / 2 = -3). solo difieren si la division no es exacta
// y los signos son distintos, y ahi el piso es 1 menos:
//     a // b  ->  a / b - (a / b * b != a && (a < 0) != (b < 0))
// repetir a y b no cambia nada porque las expresiones no tienen efectos
// secundarios. no se usa % porque no esta en el subconjunto (cpp2py no lo
// entiende y fallaria la ida y vuelta).
static Atributo division_entera(Atributo a, Atributo b) {
    no_cadena(a, "una operacion aritmetica");
    no_cadena(b, "una operacion aritmetica");
    char *cociente = binario(a, "/", b, P_PRODUCTO);
    if (a.tipo != T_FLOAT && b.tipo != T_FLOAT) {
        if (es_literal_entero(a) && es_literal_entero(b))     // los dos >= 0
            return expresion(cociente, T_INT, P_PRODUCTO, a.linea);
        char *ca = envolver(a, P_SUMA), *cb = envolver(b, P_SUMA);
        char *cod = fmt("%s - (%s * %s != %s && (%s < 0) != (%s < 0))",
                        cociente, cociente, envolver(b, P_PRODUCTO + 1), ca, ca, cb);
        return expresion(cod, T_INT, P_SUMA, a.linea);
    }
    // con floats: piso del cociente sin floor(): se trunca y se resta 1 si el
    // cociente quedo por debajo (cociente negativo no exacto)
    char *t = fmt("static_cast<long long>(%s)", cociente);
    return expresion(fmt("static_cast<double>(%s - (%s < %s))", t, cociente, t),
                     T_FLOAT, P_PRIMARIO, a.linea);
}

// (a < b) == c conserva los parentesis, sin ellos g++ da un warning
static Atributo comparacion(Atributo a, const char *op, Atributo b, int prec) {
    no_cadena(a, "una comparacion");
    no_cadena(b, "una comparacion");
    char *cod = fmt("%s %s %s", envolver(a, P_SUMA), op, envolver(b, P_SUMA));
    return expresion(cod, T_BOOL, prec, a.linea);
}

// en python 5 and 3 da 3 pero en c++ 5 && 3 da 1, por eso solo con bools
static Atributo logica(Atributo a, const char *op, Atributo b, int prec) {
    const char *op_py = strcmp(op, "&&") == 0 ? "and" : "or";
    if (a.tipo != T_BOOL || b.tipo != T_BOOL)
        error_en(a.linea, "los operandos de '%s' deben ser bool (hay %s y %s)",
                 op_py, tipo_py(a.tipo), tipo_py(b.tipo));
    // un && dentro de un || lleva parentesis, si no g++ avisa
    int minima = (prec == P_OR) ? P_AND + 1 : prec + 1;
    char *izq = envolver(a, a.prec == prec ? prec : minima);
    char *cod = fmt("%s %s %s", izq, op, envolver(b, minima));
    return expresion(cod, T_BOOL, prec, a.linea);
}

// not liga menos que == pero ! liga mas: not a == b queda como !(a == b)
static Atributo negacion(Atributo a, int linea) {
    no_cadena(a, "'not'");
    return expresion(fmt("!%s", envolver(a, P_UNARIO)), T_BOOL, P_UNARIO, linea);
}

static Atributo menos_unario(Atributo a, int linea) {
    no_cadena(a, "una operacion aritmetica");
    char *op = envolver(a, P_UNARIO);
    if (op[0] == '-') op = fmt("(%s)", op);    // para que no quede --x
    return expresion(fmt("-%s", op), a.tipo == T_FLOAT ? T_FLOAT : T_INT, P_UNARIO, linea);
}

static Atributo conversion(int tipo, Atributo a, int linea) {
    no_cadena(a, "una conversion");
    if (a.tipo == tipo) return a;
    return expresion(fmt("static_cast<%s>(%s)", tipo_cpp(tipo), a.cod), tipo, P_PRIMARIO, linea);
}

// la primera asignacion declara la variable con el tipo de la expresion.
// si pasa dentro de un if/while se declara al inicio de main, porque en c++
// la variable no existiria fuera de las llaves
static char *asignacion(Atributo id, Atributo e) {
    no_cadena(e, "una asignacion");
    const char *nombre = nombre_cpp(id.cod);
    Simbolo *s = buscar(id.cod);
    if (s) {
        if (s->tipo != e.tipo)
            error_en(id.linea, "la variable '%s' es %s y se le asigna un %s",
                     id.cod, tipo_py(s->tipo), tipo_py(e.tipo));
        return fmt("%s = %s;\n", nombre, e.cod);
    }
    if (num_simbolos == (int) (sizeof simbolos / sizeof simbolos[0]))
        error_en(id.linea, "demasiadas variables");
    simbolos[num_simbolos].nombre = id.cod;
    simbolos[num_simbolos].tipo = e.tipo;
    num_simbolos++;
    if (id.nivel == 0)
        return fmt("%s %s = %s;\n", tipo_cpp(e.tipo), nombre, e.cod);
    declaraciones_previas = fmt("%s%s %s;\n", declaraciones_previas, tipo_cpp(e.tipo), nombre);
    return fmt("%s = %s;\n", nombre, e.cod);
}

// cout << true imprime 1 y python imprime True
static char *impresion(Atributo e) {
    if (e.tipo == T_BOOL)
        return fmt("cout << (%s ? \"True\" : \"False\") << endl;\n", envolver(e, P_OR));
    return fmt("cout << %s << endl;\n", envolver(e, P_DESPLAZ + 1));
}

static void escribir_programa(const char *cuerpo) {
    printf("#include <iostream>\n");
    printf("#include \"factorial.h\"\n");
    printf("using namespace std;\n\n");
    printf("int main() {\n");
    printf("%s", indentar(declaraciones_previas));
    printf("%s", indentar(cuerpo));
    printf("    return 0;\n");
    printf("}\n");
}

int main(void) {
    // si hubo un error, error_en ya imprimio el mensaje e hizo exit(1)
    if (yyparse() != 0) return 1;
    escribir_programa(cuerpo_programa);
    return 0;
}
