#include <iostream>
#include "factorial.h"
using namespace std;

// Division entera con negativos: C++ trunca hacia cero
int main() {
    int a = -7;
    int b = 2;
    cout << a / b << endl;          // -3
    cout << 7 / -2 << endl;         // -3
    cout << -7 / -2 << endl;        // 3
    cout << -8 / 2 << endl;         // -4 (exacta)
    cout << 0 / -5 << endl;         // 0
    int c = (a - 10) / (b + 1);     // -17 / 3 = -5
    cout << c << endl;
    cout << a / b / 2 << endl;      // -3 / 2 = -1
    int i = -10;
    while (i <= 10) {
        cout << i / 3 << endl;
        i = i + 4;
    }
    cout << -factorial(5) / 7 << endl;   // -120 / 7 = -17
    return 0;
}
