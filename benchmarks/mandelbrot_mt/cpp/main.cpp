
#include <cstdint>
#include <cstdio>
#include <thread>
static int64_t chunk(int y0, int y1, int size) {
    double inv = 2.0 / (double)size;
    int64_t chk = 0;
    for (int y = y0; y < y1; y++) {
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
    return chk;
}
int main() {
    int sz = 4000, q = sz / 4;
    int64_t r[4] = {0};
    std::thread th[4];
    for (int i = 0; i < 4; i++) th[i] = std::thread([&, i]() { r[i] = chunk(i*q, (i+1)*q, sz); });
    for (int i = 0; i < 4; i++) th[i].join();
    std::printf("%lld\n", (long long)(r[0] ^ r[1] ^ r[2] ^ r[3]));
    return 0;
}
