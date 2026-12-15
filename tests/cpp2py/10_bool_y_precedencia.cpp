#include <iostream>
#include "factorial.h"
using namespace std;

int main() {
    bool t = true;
    bool f = false;
    int a = 3;
    int b = 4;
    cout << t << endl;
    cout << f << endl;
    cout << (a < b) << endl;
    cout << (t && f) << endl;
    cout << (t || f && f) << endl;
    cout << (!t == f) << endl;
    cout << (!a == b) << endl;
    cout << (!(a == b)) << endl;
    bool mayor = a * 2 > b + 1;
    cout << mayor << endl;
    cout << (a + b * 2) << endl;
    cout << ((a + b) * 2) << endl;
    cout << (-a + b) << endl;
    cout << (-(a + b)) << endl;
    cout << (a - b - 1) << endl;
    cout << (a - (b - 1)) << endl;
    if (!f && a != b || false) {
        cout << "condicion compuesta" << endl;
    }
    return 0;
}
