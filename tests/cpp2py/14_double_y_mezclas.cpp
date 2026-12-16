#include <iostream>
#include "factorial.h"
using namespace std;

int main() {
    double precio = 12.5;
    int cantidad = 4;
    double total = precio * cantidad;
    cout << total << endl;
    double descuento = total * 0.1;
    cout << descuento << endl;
    total = total - descuento;
    cout << total << endl;
    double mitad = 2.5;
    while (mitad > 0.2) {
        mitad = mitad / 2;
    }
    cout << mitad << endl;
    bool caro = total >= 45.0;
    cout << caro << endl;
    int entero = 3;
    double suma = entero + 0.25;
    cout << suma << endl;
    cout << -suma << endl;
    cout << 1.5 * 2 << endl;
    return 0;
}
