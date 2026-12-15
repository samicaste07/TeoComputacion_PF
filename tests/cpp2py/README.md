# Pruebas de cpp2py

- `NN_nombre.cpp`: programa valido. `NN_nombre.esperado` es lo que imprime al compilarlo con `g++ -std=c++17 -I.` (desde la raiz). La traduccion a Python tiene que imprimir lo mismo.
- `eNN_nombre.cpp`: programa con error. `eNN_nombre.error` tiene solo el numero de linea del error. cpp2py debe dar un mensaje de error con esa linea en vez de traducir.

Los programas 01 a 04 son los ejemplos del enunciado.

En 09 y 14 hay doubles que en C++ salen sin decimales (`50`, `3`) y en Python como `50.0` y `3.0`. Esa diferencia la permite el enunciado.
