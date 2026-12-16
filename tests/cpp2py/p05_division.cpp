#include <iostream>
#include "factorial.h"
using namespace std;

// division entera (int / int) y real (con un double)
int main() {
    int a = 17;
    int b = 4;
    cout << a / b << endl;
    cout << a / 4.0 << endl;
    double x = a / b;
    cout << x << endl;
    double y = a;
    y = y / b;
    cout << y << endl;
    int m = 7 / 2 * 2;
    cout << m << endl;
    cout << (a + b) / (b - 1) << endl;
    int k = static_cast<int>(2.5 * 3);
    cout << k << endl;
    cout << 1 / 3.0 << endl;
    cout << a / b / 2 << endl;
    cout << a / (b / 2) << endl;
    return 0;
}
