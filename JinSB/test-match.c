#include "Match.h"
#include <assert.h>
int main(void) {
    SSMatch m = SSStart();
    SSConsider(&m, -8, 0);
    SSConsider(&m, 2, 1);
    SSConsider(&m, NAN, 2);
    assert(SSResult(m) == -1);
    SSConsider(&m, 0.5, 3);
    assert(SSResult(m) == 3);
    SSConsider(&m, -0.48, 4);
    assert(SSResult(m) == -1);
    SSConsider(&m, 0.03, 5);
    assert(SSResult(m) == 5);
}
