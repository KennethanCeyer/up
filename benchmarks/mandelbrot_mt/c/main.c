
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
typedef struct { int y0, y1, size; int64_t res; } Arg;
static void *worker(void *p) {
    Arg *a = (Arg*)p;
    int size = a->size;
    double inv = 2.0 / (double)size;
    int64_t chk = 0;
    for (int y = a->y0; y < a->y1; y++) {
        double ci = (double)y * inv - 1.0;
        int64_t byteAcc = 0; int bitNum = 0;
        for (int x = 0; x < size; x++) {
            double cr = (double)x * inv - 1.5;
            double zr = 0, zi = 0, tr = 0, ti = 0;
            int i = 0;
            while (i < 50 && tr + ti <= 4.0) {
                zi = 2.0 * zr * zi + ci;
                zr = tr - ti + cr;
                tr = zr * zr; ti = zi * zi;
                i++;
            }
            byteAcc <<= 1;
            if (tr + ti <= 4.0) byteAcc |= 1;
            if (++bitNum == 8) { chk = (chk * 31 + byteAcc) & 2147483647; byteAcc = 0; bitNum = 0; }
        }
        if (bitNum > 0) { byteAcc <<= (8 - bitNum); chk = (chk * 31 + byteAcc) & 2147483647; }
    }
    a->res = chk;
    return NULL;
}
int main(void) {
    int sz = 4000, q = sz / 4;
    pthread_t th[4]; Arg args[4] = {{0,q,sz,0},{q,2*q,sz,0},{2*q,3*q,sz,0},{3*q,sz,sz,0}};
    for (int i = 0; i < 4; i++) pthread_create(&th[i], NULL, worker, &args[i]);
    for (int i = 0; i < 4; i++) pthread_join(th[i], NULL);
    printf("%lld\n", (long long)(args[0].res ^ args[1].res ^ args[2].res ^ args[3].res));
    return 0;
}
