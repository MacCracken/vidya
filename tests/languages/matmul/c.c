#include <stdio.h>
#include <stdlib.h>
int main(void) {
    const long n = 400;
    double *a = malloc(n * n * 8), *b = malloc(n * n * 8), *c = calloc(n * n, 8);
    for (long i = 0; i < n * n; i++) { a[i] = (double)(i % 7); b[i] = (double)(i % 5); }
    for (long i = 0; i < n; i++)
        for (long k = 0; k < n; k++) {
            double x = a[i * n + k];
            for (long j = 0; j < n; j++) c[i * n + j] += x * b[k * n + j];
        }
    double sum = 0;
    for (long i = 0; i < n * n; i++) sum += c[i];
    printf("%ld\n", (long)sum);
}
