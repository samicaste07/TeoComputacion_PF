#include <iostream>
#include "factorial.h"
using namespace std;

int main() {
    int n = 27;
    int pasos = 0;
    int maximo = n;
    while (n != 1) {
        if (n - n / 2 * 2 == 0) {
            n = n / 2;
        } else {
            n = 3 * n + 1;
        }
        if (n > maximo) {
            maximo = n;
        }
        pasos = pasos + 1;
    }
    cout << pasos << endl;
    cout << maximo << endl;
    return 0;
}
