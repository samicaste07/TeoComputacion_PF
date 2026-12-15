#include <iostream>
#include "factorial.h"
using namespace std;

// else colgante: sin llaves el else es del if mas cercano
int main() {
    int a = 0;
    int b = 1;

    // el else es del if (b > 0); como a = 0 no se imprime nada
    if (a > 0)
        if (b > 0)
            cout << "uno" << endl;
        else
            cout << "dos" << endl;
    cout << "fin1" << endl;

    // con llaves el else pasa a ser del if externo
    if (a > 0) {
        if (b > 0)
            cout << "tres" << endl;
    } else
        cout << "cuatro" << endl;

    // else colgante con else if
    if (b > 0)
        if (a > 0)
            cout << "cinco" << endl;
        else if (a == 0)
            cout << "seis" << endl;
        else
            cout << "siete" << endl;
    return 0;
}
