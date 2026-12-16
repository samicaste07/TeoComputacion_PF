#include <iostream>
#include "factorial.h"
using namespace std;

int main() {
    int n = 2;
    int cantidad = 0;
    while (n <= 30) {
        bool primo = true;
        int d = 2;
        while (d * d <= n && primo) {
            if (n - n / d * d == 0) {
                primo = false;
            }
            d = d + 1;
        }
        if (primo) {
            cout << n << endl;
            cantidad = cantidad + 1;
        }
        n = n + 1;
    }
    cout << "cantidad de primos:" << endl;
    cout << cantidad << endl;
    return 0;
}
