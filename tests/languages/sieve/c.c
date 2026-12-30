#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) {
    const long n = 20000000;
    unsigned char *s = malloc(n + 1);
    memset(s, 1, n + 1);
    for (long i = 2; i * i <= n; i++)
        if (s[i]) for (long j = i * i; j <= n; j += i) s[j] = 0;
    long count = 0;
    for (long i = 2; i <= n; i++) if (s[i]) count++;
    printf("%ld\n", count);
}
