#include <iostream>
#include "factorial.h"
using namespace std;

// bool, operadores logicos, impresion de bool y precedencia de !
int main() {
    int a = 5;
    int b = 0;
    bool p = a > 3 && b == 0;
    bool q = !p || a < 0;
    cout << p << endl;
    cout << q << endl;
    cout << (!a == b) << endl;
    cout << !(a == b) << endl;
    cout << (a && b) << endl;
    cout << (a || b) << endl;
    cout << (p == q) << endl;
    cout << (a > b == p) << endl;
    bool r = true;
    r = !r;
    cout << r << endl;
    cout << p + p + a << endl;
    if (!b)
        cout << "b es cero" << endl;
    if (p && !q || false)
        cout << "p y no q" << endl;
    return 0;
}
