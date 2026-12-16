#include <iostream>
#include "factorial.h"
using namespace std;

int main() {
    int i = 0;
    while (i < 8) {
        if (i < 4) {
            if (i < 2) {
                if (i == 0) {
                    cout << "cero" << endl;
                } else {
                    cout << "uno" << endl;
                }
            } else {
                if (i == 2) {
                    cout << "dos" << endl;
                } else {
                    cout << "tres" << endl;
                }
            }
        } else {
            if (i < 6) {
                if (i == 4) {
                    cout << "cuatro" << endl;
                } else {
                    cout << "cinco" << endl;
                }
            } else {
                cout << "seis o mas" << endl;
            }
        }
        i = i + 1;
    }
    return 0;
}
