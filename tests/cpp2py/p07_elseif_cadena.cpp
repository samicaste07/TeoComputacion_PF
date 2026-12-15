#include <iostream>
#include "factorial.h"
using namespace std;

// cadena de else if (se traduce como elif)
int main() {
    int x = 0;
    while (x < 5) {
        if (x == 0)
            cout << "cero" << endl;
        else if (x == 1)
            cout << "uno" << endl;
        else if (x == 2) {
            cout << "dos" << endl;
        } else {
            if (x == 3)
                cout << "tres" << endl;
            else
                cout << "otro" << endl;
        }
        x = x + 1;
    }
    return 0;
}
