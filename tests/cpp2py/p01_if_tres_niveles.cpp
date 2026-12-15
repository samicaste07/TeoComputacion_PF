#include <iostream>
#include "factorial.h"
using namespace std;

// if-else anidados en tres niveles, recorridos con un while
int main() {
    int n = 0;
    while (n < 8) {
        if (n > 1) {
            if (n > 3) {
                if (n > 5) {
                    cout << "grande" << endl;
                } else {
                    cout << "mediano" << endl;
                }
            } else {
                if (n == 2) {
                    cout << "dos" << endl;
                } else {
                    cout << "tres" << endl;
                }
            }
        } else {
            cout << "chico" << endl;
        }
        n = n + 1;
    }
    return 0;
}
