# Informe: numerales romanos y bloques con INDENT/DEDENT

## 1. ¿Por qué el lenguaje de los numerales romanos válidos es regular?

En `calc_rom.l` el analizador léxico reconoce un numeral válido con esta expresión regular:

```
M{0,3}(CM|CD|D?C{0,3})(XC|XL|L?X{0,3})(IX|IV|V?I{0,3})
```

Se lee por bloques, de izquierda a derecha:

| Bloque | Parte de la expresión | Valores que cubre |
|---|---|---|
| Miles | `M{0,3}` | 0, 1000, 2000, 3000 |
| Centenas | `CM\|CD\|D?C{0,3}` | 900, 400, o 0 a 3 C con una D opcional antes (0, 100, …, 800) |
| Decenas | `XC\|XL\|L?X{0,3}` | 90, 40, 0 a 80 |
| Unidades | `IX\|IV\|V?I{0,3}` | 9, 4, 0 a 8 |

Cada bloque admite solo un número finito de opciones (4 para los miles y 10 para cada uno de los otros), así que la expresión describe exactamente los numerales del 1 al 3999. La única cadena que también calza con la expresión es la vacía, pero Flex nunca devuelve un token vacío, así que en la práctica no aparece.

El lenguaje es regular por dos razones, y cualquiera de las dos basta:

- **Es finito.** Hay exactamente 3999 numerales válidos, y todo lenguaje finito es regular: basta con la unión de sus 3999 cadenas. Nuestra expresión es solo una forma más corta de escribir esa unión.
- **Lo describe una expresión regular.** Por el teorema de Kleene, todo lenguaje descrito por una expresión regular es reconocido por un autómata finito. Ese autómata solo necesita recordar en qué bloque va y cuántas letras repetidas lleva en ese bloque, que nunca son más de 3. Son finitos estados y no hay que contar nada sin límite.

Los numerales mal formados se detectan con una segunda regla, `[IVXLCDM]+`, que acepta cualquier secuencia de letras romanas. Flex usa la regla del match más largo: con `IIII`, la primera regla solo puede tomar `III`, mientras que la segunda toma las cuatro letras. Gana la segunda y se informa "numeral mal formado", en vez de leer `III` seguido de `I`. Si las dos reglas reconocen la misma longitud, gana la primera, que es la del numeral válido.

El valor del numeral se calcula en la acción de C: se suman los valores de las letras y se resta una letra cuando vale menos que la siguiente (`IV`, `XC`, `CM`). La expresión regular ya garantizó que la cadena está bien formada, así que esa regla simple siempre da el valor correcto.

Las *expresiones* de la calculadora, en cambio, no son regulares: los paréntesis pueden anidarse sin límite, `((V+II)*III)`. Por eso esa parte la reconoce la gramática de Yacc y no Flex.

## 2. ¿Por qué no basta una expresión regular para reconocer bloques bien anidados?

En Python, la sangría marca dónde empieza y termina cada bloque. El analizador léxico de `py2cpp` la convierte en tokens: `INDENT` cuando una línea está más adentro que la anterior y `DEDENT` cuando sale de un bloque. Así, cada `INDENT` se cierra con un `DEDENT`, igual que un paréntesis que abre y otro que cierra.

El problema es que los bloques se pueden anidar a cualquier profundidad. Reconocer secuencias bien anidadas es lo mismo que reconocer el lenguaje { INDENTⁿ DEDENTⁿ : n ≥ 0 }, que es la versión con sangrías de { aⁿbⁿ }. Ese lenguaje no es regular, y se demuestra con el lema del bombeo para lenguajes regulares:

- Supongamos que fuera regular, con longitud de bombeo p.
- Tomamos s = INDENTᵖ DEDENTᵖ, que pertenece al lenguaje y tiene longitud mayor que p.
- Toda división s = xyz con |xy| ≤ p y |y| ≥ 1 deja a y formada solo por `INDENT`.
- Al bombear, xy²z tiene más `INDENT` que `DEDENT`, así que no pertenece al lenguaje. Esto contradice el lema, y por lo tanto el lenguaje no es regular.

Dicho de otra forma, un autómata finito tiene una cantidad fija de estados y no puede recordar cuántos bloques hay abiertos si ese número no tiene límite. Además, para saber cuántos `DEDENT` emitir, el analizador léxico tiene que recordar la columna de *cada* bloque abierto, no solo cuántos hay. Por eso en `py2cpp.l` la expresión regular solo mide los espacios del inicio de la línea (`[ \t]+`), y la decisión la toma el código C con una pila.

### La pila de sangrías y el autómata de pila

La pila de `py2cpp.l` (`pila[]` y `tope`) funciona como la pila de un autómata de pila:

- Al empezar, la pila tiene solo la columna 0, que es el nivel superior. Cumple el papel del símbolo inicial Z₀ de un autómata de pila.
- Si una línea empieza en una columna **mayor** que el tope, se apila esa columna y se emite `INDENT`. Es una transición que hace *push*.
- Si empieza en una columna **menor**, se desapila mientras el tope sea mayor que la columna, y se emite un `DEDENT` por cada columna que se saca. Son transiciones que hacen *pop*.
- Si después de desapilar la columna no coincide con el nuevo tope, la línea no corresponde a ningún bloque abierto y se informa un error. Equivale a que el autómata no tenga ninguna transición posible y rechace la entrada.
- Al llegar al final del archivo se desapila todo hasta dejar solo el 0, emitiendo los `DEDENT` que falten. Es como aceptar con la pila en su estado inicial.

Por ejemplo, con este programa:

```
if a:            # columna 0  -> pila [0]
    if b:        # columna 4  -> INDENT, pila [0, 4]
        x = 1    # columna 8  -> INDENT, pila [0, 4, 8]
    y = 2        # columna 4  -> DEDENT, pila [0, 4]
z = 3            # columna 0  -> DEDENT, pila [0]
```

Si la última línea empezara en la columna 2, se desapilaría el 4, quedaría el 0 en el tope, y como 2 ≠ 0 sería un error de sangría.

Hay una diferencia con el autómata de pila de la teoría: ahí el alfabeto de la pila es finito, y nuestra pila guarda números de columna. Para un programa dado, igual hay un número finito de columnas distintas, así que la idea es la misma.

Después, la gramática de Yacc trata `INDENT` y `DEDENT` como las llaves de C++:

```
bloque : NEWLINE INDENT sentencias_no_vacia DEDENT
```

Esa regla es libre de contexto, del mismo tipo que S → ( S ) S | ε, y el parser LALR de Bison la reconoce con su propia pila. En resumen, la parte de los bloques que no es regular la resuelven dos pilas: la de sangrías en el analizador léxico, que decide cuántos `INDENT` y `DEDENT` emitir, y la del parser, que comprueba que estén bien emparejados.
