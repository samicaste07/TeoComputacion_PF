#include <iostream>
#include "factorial.h"
using namespace std;

int main() {
    // comentario de una linea
    int x = 10; // comentario al final
    /* comentario
       de varias lineas */
    int y;
    y = x * 2;
    if (x > 5) {
    } else {
        cout << "no se imprime" << endl;
    }
    if (y < 0) {
        cout << "tampoco" << endl;
    } else {
    }
    while (x > 100) {
    }
    cout << "dijo \"hola\" /* esto no es comentario */" << endl;
    cout << "barras // dentro de la cadena" << endl;
    cout << y << endl;
    return 0;
}
