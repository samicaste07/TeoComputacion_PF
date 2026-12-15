#include <iostream>
#include "factorial.h"
using namespace std;

int main() {
    int a = 7;
    int b = 2;
    double x = 7.0;
    cout << a / b << endl;
    cout << x / b << endl;
    cout << a / 2.0 << endl;
    cout << a / b * b << endl;
    cout << a - a / b * b << endl;
    double y = a / b;
    cout << y << endl;
    double z = x / 4;
    cout << z << endl;
    int c = 100;
    cout << c / 3 / 3 << endl;
    cout << c / (3 * 3) << endl;
    cout << 1 / 4 << endl;
    cout << 1.0 / 4 << endl;
    double prom = (a + b + c) / 3.0;
    if (prom > 36.0) {
        cout << "promedio alto" << endl;
    }
    return 0;
}
