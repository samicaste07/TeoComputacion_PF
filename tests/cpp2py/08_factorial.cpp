#include <iostream>
#include "factorial.h"
using namespace std;

int main() {
    cout << factorial(0) << endl;
    cout << factorial(1) << endl;
    cout << factorial(10) << endl;
    int n = 6;
    int combinaciones = factorial(n) / (factorial(2) * factorial(n - 2));
    cout << combinaciones << endl;
    int i = 0;
    int suma = 0;
    while (i <= 4) {
        suma = suma + factorial(i) * 2;
        i = i + 1;
    }
    cout << suma << endl;
    cout << factorial(factorial(2) + 1) << endl;
    cout << factorial(n) / 2 + 1 << endl;
    return 0;
}
