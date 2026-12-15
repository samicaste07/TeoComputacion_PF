"""Compara la salida del programa C++ con la de su traduccion.

uso: python3 compara.py salida_cpp.txt salida_py.txt

Las lineas deben coincidir palabra por palabra. Para numeros se acepta la
diferencia de formato que permite el enunciado: 3 frente a 3.0, o una
diferencia relativa menor que 1e-6. Ademas, como cout imprime los double
con 6 cifras significativas (como %g) y print de Python con todas, se
acepta que el valor de Python formateado con %g sea igual al de C++
(por ejemplo 0.333333 frente a 0.3333333333333333).
"""
import sys


def numero(s):
    try:
        return float(s)
    except ValueError:
        return None


def iguales(a, b):
    if a == b:
        return True
    x, y = numero(a), numero(b)
    if x is None or y is None:
        return False
    if x == y:
        return True
    if '%g' % y == a:
        return True
    return abs(x - y) < 1e-6 * max(abs(x), abs(y))


def main():
    with open(sys.argv[1], encoding='utf-8') as f:
        cpp = f.read().splitlines()
    with open(sys.argv[2], encoding='utf-8') as f:
        py = f.read().splitlines()
    if len(cpp) != len(py):
        print(f"    distinta cantidad de lineas: C++ {len(cpp)}, traduccion {len(py)}")
        return 1
    for i, (a, b) in enumerate(zip(cpp, py), 1):
        pa, pb = a.split(), b.split()
        if len(pa) != len(pb) or not all(iguales(p, q) for p, q in zip(pa, pb)):
            print(f"    linea {i}: C++ '{a}'  traduccion '{b}'")
            return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
