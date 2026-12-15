#include <iostream>
#include "factorial.h"
using namespace std;

// declaraciones sin valor, conversiones de tipo, bloques vacios (pass)
int main() {
    int a;
    double d;
    bool f;
    a = 4;
    d = a;
    f = a > 3;
    cout << a << endl;
    cout << d << endl;
    cout << f << endl;
    if (a > 0) {
        int interno = a * 2;
        cout << interno << endl;
    }
    if (a < 0) {
    } else {
    }
    while (a > 10) {
    }
    {
        int suelto = 9;
        cout << suelto << endl;
    }
    int z;
    if (a == 4)
        z = 1;
    else
        z = 2;
    cout << z << endl;
    return 0;
}
