#include <iostream>
#include "factorial.h"
using namespace std;

int main() {
    int n = 3;
    while (n > 0) {
        int ultimo = n;
        n = n - 1;
    }
    cout << ultimo << endl;
    return 0;
}
