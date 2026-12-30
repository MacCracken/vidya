#include <stdio.h>
int main(void) {
    unsigned long best = 0, at = 0;
    for (unsigned long n = 1; n < 1000000; n++) {
        unsigned long x = n, steps = 1;
        while (x != 1) { x = x % 2 == 0 ? x / 2 : 3 * x + 1; steps++; }
        if (steps > best) { best = steps; at = n; }
    }
    printf("%lu %lu\n", at, best);
}
