#!/bin/bash
# Bateria de pruebas de cpp2py (se ejecuta con: make test)
#
#  - tests/cpp2py/NOMBRE.cpp      programa valido: se compila con g++ y se
#    ejecuta; se traduce con cpp2py y se ejecuta con python3; las dos
#    salidas deben ser iguales (tests/compara.py).
#    Si existe ./py2cpp tambien se prueba la ida y vuelta
#    C++ -> Python -> C++: el C++ final debe imprimir lo mismo.
#  - tests/cpp2py/err_NOMBRE.cpp  programa con error: cpp2py debe fallar y
#    su mensaje debe ser igual a tests/cpp2py/err_NOMBRE.esperado.
#  - tests/cpp2py/NOMBRE.cpp con un archivo NOMBRE.error al lado (que tiene
#    solo el numero de linea): cpp2py debe fallar con un mensaje que diga
#    "línea N".
#
# Los archivos generados quedan en tests/cpp2py/salida/ para revisarlos.

cd "$(dirname "$0")/.." || exit 1
DIR=tests/cpp2py
OUT=$DIR/salida
mkdir -p "$OUT"
ok=0
fallas=0

pasa()  { echo "  OK     $1"; ok=$((ok + 1)); }
falla() { echo "  FALLA  $1: $2"; fallas=$((fallas + 1)); }

echo "cpp2py:"
for f in "$DIR"/*.cpp; do
    base=$(basename "$f" .cpp)

    if [[ $base == err_* ]]; then
        if ./cpp2py < "$f" > "$OUT/$base.py" 2> "$OUT/$base.err"; then
            falla "$base" "se esperaba un error y se tradujo"
        elif ! diff -q "$DIR/$base.esperado" "$OUT/$base.err" > /dev/null; then
            falla "$base" "mensaje distinto: $(cat "$OUT/$base.err")"
        else
            pasa "$base  ->  $(cat "$OUT/$base.err")"
        fi
        continue
    fi

    if [ -f "$DIR/$base.error" ]; then   # formato eNN_*.cpp + .error (solo la linea)
        linea=$(grep -oE '[0-9]+' "$DIR/$base.error" | head -n 1)
        if ./cpp2py < "$f" > "$OUT/$base.py" 2> "$OUT/$base.err"; then
            falla "$base" "se esperaba un error en la línea $linea y se tradujo"
        elif ! grep -qE "l(í|i)nea $linea([^0-9]|$)" "$OUT/$base.err"; then
            falla "$base" "el mensaje no indica la línea $linea: $(cat "$OUT/$base.err")"
        else
            pasa "$base  ->  $(cat "$OUT/$base.err")"
        fi
        continue
    fi

    if ! g++ -std=c++17 -I. -o "$OUT/$base.bin" "$f" 2> "$OUT/$base.gcc"; then
        falla "$base" "el programa C++ no compila con g++"; continue
    fi
    "$OUT/$base.bin" > "$OUT/$base.cpp.out"

    if ! ./cpp2py < "$f" > "$OUT/$base.py" 2> "$OUT/$base.err"; then
        falla "$base" "cpp2py: $(cat "$OUT/$base.err")"; continue
    fi
    python3 "$OUT/$base.py" > "$OUT/$base.py.out" 2>&1
    if ! python3 tests/compara.py "$OUT/$base.cpp.out" "$OUT/$base.py.out"; then
        falla "$base" "la traduccion imprime distinto"; continue
    fi

    if [ -x ./py2cpp ]; then           # ida y vuelta C++ -> Python -> C++
        if ! ./py2cpp < "$OUT/$base.py" > "$OUT/$base.vuelta.cpp" 2> "$OUT/$base.err" ||
           ! g++ -std=c++17 -I. -o "$OUT/$base.vuelta.bin" "$OUT/$base.vuelta.cpp" 2> "$OUT/$base.gcc"; then
            falla "$base" "ida y vuelta: py2cpp o g++ fallo"; continue
        fi
        "$OUT/$base.vuelta.bin" > "$OUT/$base.vuelta.out"
        if ! python3 tests/compara.py "$OUT/$base.cpp.out" "$OUT/$base.vuelta.out"; then
            falla "$base" "ida y vuelta imprime distinto"; continue
        fi
        pasa "$base (traduccion e ida y vuelta)"
    else
        pasa "$base"
    fi
done

[ -x ./py2cpp ] || echo "  (sin ./py2cpp: no se probo la ida y vuelta)"
echo "cpp2py: $ok OK, $fallas fallas"
[ "$fallas" -eq 0 ]
