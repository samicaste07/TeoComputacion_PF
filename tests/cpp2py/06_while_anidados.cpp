#include <iostream>
#include "factorial.h"
using namespace std;

int main() {
    int fila = 1;
    int total = 0;
    while (fila <= 4) {
        int col = 1;
        int producto = 0;
        while (col <= fila) {
            producto = fila * col;
            total = total + producto;
            col = col + 1;
        }
        cout << producto << endl;
        fila = fila + 1;
    }
    cout << total << endl;

    int a = 0;
    int pasos = 0;
    while (a < 3) {
        int b = 0;
        while (b < 3) {
            int c = 0;
            while (c < 2) {
                pasos = pasos + 1;
                c = c + 1;
            }
            b = b + 1;
        }
        a = a + 1;
    }
    cout << pasos << endl;
    return 0;
}
