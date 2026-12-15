#include <iostream>
#include "factorial.h"
using namespace std;

// comentarios, literales y menos unario
int main() {
    int x = 010;    /* literal octal: vale 8 */
    double y = .5;
    double w = 2.;
    double e = 1e3;
    cout << x << endl;          // 8
    cout << y + w << endl;      // 2.5
    cout << e << endl;
    cout << -x + 3 << endl;
    cout << -(x - 10) << endl;
    cout << - -x << endl;
    /* comentario
       de varias lineas */ cout << "fin /* no es comentario */ // tampoco" << endl;
    cout << "comillas \"escapadas\"" << endl;
    return 0;
}
