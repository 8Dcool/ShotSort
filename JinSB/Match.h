// Only consider screenshots created around this capture, never the latest photo in general.
#pragma once
#include <math.h>
typedef struct { double best, next; long index; } SSMatch;
static inline SSMatch SSStart(void) { return (SSMatch){INFINITY, INFINITY, -1}; }
static inline void SSConsider(SSMatch *m, double delta, long index) {
    if (!isfinite(delta) || delta < -1.5 || delta > 1.5) return;
    double d = fabs(delta);
    if (d < m->best) {
        m->next = m->best;
        m->best = d;
        m->index = index;
    } else if (d < m->next) {
        m->next = d;
    }
}
static inline long SSResult(SSMatch m) {
    return m.index >= 0 && m.next - m.best > 0.15 ? m.index : -1;
}
