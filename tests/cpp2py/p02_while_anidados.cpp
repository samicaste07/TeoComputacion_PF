#include <iostream>
#include "factorial.h"
using namespace std;

// lazos while anidados (tres niveles)
int main() {
    int i = 1;
    int total = 0;
    while (i <= 4) {
        int j = 1;
        while (j <= i) {
            total = total + i * j;
            cout << i * j << endl;
            j = j + 1;
        }
        i = i + 1;
    }
    cout << total << endl;

    int a = 0;
    int cuenta = 0;
    while (a < 3) {
        int b = 0;
        while (b < 3) {
            int c = 0;
            while (c < 3) {
                cuenta = cuenta + 1;
                c = c + 1;
            }
            b = b + 1;
        }
        a = a + 1;
    }
    cout << cuenta << endl;
    return 0;
}
