#include <iostream>
#include "factorial.h"
using namespace std;

// aritmetica con double e impresion (cout usa 6 cifras significativas)
int main() {
    double a = 0.1;
    double b = 0.2;
    cout << a + b << endl;
    double r = 10 / 4.0;
    cout << r << endl;
    int t = 10;
    double prom = t / 3.0;
    cout << prom << endl;
    cout << (a < b) << endl;
    double grande = 123456.0 * 1000;
    cout << grande << endl;
    double suma = 0;
    int i = 0;
    while (i < 4) {
        suma = suma + 0.25;
        i = i + 1;
    }
    cout << suma << endl;
    if (suma == 1.0)
        cout << "suma exacta" << endl;
    return 0;
}
