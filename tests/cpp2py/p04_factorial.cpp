#include <iostream>
#include "factorial.h"
using namespace std;

// factorial en lazos, en expresiones y anidado
int main() {
    int n = 0;
    while (n <= 10) {
        cout << factorial(n) << endl;
        n = n + 2;
    }
    int comb = factorial(6) / (factorial(2) * factorial(4));
    cout << comb << endl;
    bool es6 = factorial(3) == 6;
    cout << es6 << endl;
    cout << factorial(factorial(3)) << endl;
    cout << factorial(20) << endl;
    cout << factorial(5) / factorial(3) - 1 << endl;
    return 0;
}
