#include <iostream>
#include "factorial.h"
using namespace std;

int main() {
    int a = 5;
    int b = 0;

    if (a > 0)
        if (b > 0)
            cout << "a y b positivos" << endl;
        else
            cout << "solo a positivo" << endl;

    if (a < 0)
        if (b > 0)
            cout << "no deberia salir" << endl;
        else
            cout << "tampoco" << endl;
    cout << "sin salida arriba" << endl;

    if (a > 0) {
        if (b > 0)
            cout << "no" << endl;
    } else
        cout << "no" << endl;
    cout << "llaves cambian el dueño del else" << endl;

    if (a > 1)
        if (a > 2)
            if (a > 10)
                cout << "mayor que 10" << endl;
            else
                cout << "entre 3 y 10" << endl;
        else
            cout << "es 2" << endl;
    else
        cout << "menor o igual a 1" << endl;
    return 0;
}
