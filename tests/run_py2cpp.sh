#!/bin/bash
# Bateria de pruebas de py2cpp (se ejecuta con: make test)
#
#  - tests/py2cpp/NOMBRE.py      programa valido: se ejecuta con python3; se
#    traduce con py2cpp, se compila con g++ -std=c++17 y se ejecuta; las dos
#    salidas deben ser iguales (tests/compara.py).
#    Si existe ./cpp2py tambien se prueba la ida y vuelta
#    Python -> C++ -> Python: el Python final debe imprimir lo mismo.
#  - tests/py2cpp/err_NOMBRE.py  programa con error. Su primera linea es
#    "# error esperado en la línea N": py2cpp debe fallar (codigo de salida
#    distinto de 0) y su mensaje de error (por stdout o stderr) debe
#    mencionar "línea N".
#
# Los archivos generados quedan en tests/py2cpp/salida/ para revisarlos.

cd "$(dirname "$0")/.." || exit 1
DIR=tests/py2cpp
OUT=$DIR/salida

echo "py2cpp:"
if [ ! -x ./py2cpp ]; then
    echo "  (no existe ./py2cpp: pruebas omitidas)"
    exit 0
fi

mkdir -p "$OUT"
ok=0
fallas=0

pasa()  { echo "  OK     $1"; ok=$((ok + 1)); }
falla() { echo "  FALLA  $1: $2"; fallas=$((fallas + 1)); }

for f in "$DIR"/*.py; do
    base=$(basename "$f" .py)

    if [[ $base == err_* ]]; then
        linea=$(head -n 1 "$f" | grep -oE '[0-9]+')
        # el mensaje puede salir por stdout o por stderr: se revisan las dos
        if ./py2cpp < "$f" > "$OUT/$base.err" 2>&1; then
            falla "$base" "se esperaba un error en la línea $linea y se tradujo"
        elif ! grep -qiE "(l(í|i)nea|line) $linea([^0-9]|$)" "$OUT/$base.err"; then
            falla "$base" "el mensaje no indica la línea $linea: $(cat "$OUT/$base.err")"
        else
            pasa "$base  ->  $(cat "$OUT/$base.err")"
        fi
        continue
    fi

    python3 "$f" > "$OUT/$base.py.out" 2>&1

    if ! ./py2cpp < "$f" > "$OUT/$base.cpp" 2> "$OUT/$base.err"; then
        falla "$base" "py2cpp: $(cat "$OUT/$base.err")"; continue
    fi
    if ! g++ -std=c++17 -I. -o "$OUT/$base.bin" "$OUT/$base.cpp" 2> "$OUT/$base.gcc"; then
        falla "$base" "la traduccion no compila con g++ (ver $OUT/$base.gcc)"; continue
    fi
    "$OUT/$base.bin" > "$OUT/$base.cpp.out"
    if ! python3 tests/compara.py "$OUT/$base.cpp.out" "$OUT/$base.py.out"; then
        falla "$base" "la traduccion imprime distinto"; continue
    fi

    if [ -x ./cpp2py ]; then           # ida y vuelta Python -> C++ -> Python
        if ! ./cpp2py < "$OUT/$base.cpp" > "$OUT/$base.vuelta.py" 2> "$OUT/$base.err"; then
            falla "$base" "ida y vuelta: cpp2py fallo: $(cat "$OUT/$base.err")"; continue
        fi
        python3 "$OUT/$base.vuelta.py" > "$OUT/$base.vuelta.out" 2>&1
        if ! python3 tests/compara.py "$OUT/$base.cpp.out" "$OUT/$base.vuelta.out"; then
            falla "$base" "ida y vuelta imprime distinto"; continue
        fi
        pasa "$base (traduccion e ida y vuelta)"
    else
        pasa "$base"
    fi
done

echo "py2cpp: $ok OK, $fallas fallas"
[ "$fallas" -eq 0 ]
