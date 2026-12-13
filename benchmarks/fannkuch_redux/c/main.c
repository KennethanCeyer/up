
#include <stdio.h>
static void fannkuch(int n) {
    int perm[16], perm1[16], count[16];
    for (int i = 0; i < n; i++) perm1[i] = i;
    int maxFlips = 0, checksum = 0, permCount = 0, r = n;
    for (;;) {
        while (r != 1) { count[r-1] = r; r--; }
        for (int i = 0; i < n; i++) perm[i] = perm1[i];
        int flips = 0, k = perm[0];
        while (k != 0) {
            int k2 = (k + 1) >> 1;
            for (int i = 0; i < k2; i++) { int t = perm[i]; perm[i] = perm[k-i]; perm[k-i] = t; }
            flips++; k = perm[0];
        }
        if (flips > maxFlips) maxFlips = flips;
        checksum += (permCount & 1) ? -flips : flips;
        permCount++;
        for (;;) {
            if (r == n) { printf("%d\nPfannkuchen(%d) = %d\n", checksum, n, maxFlips); return; }
            int p0 = perm1[0];
            for (int i = 0; i < r; i++) perm1[i] = perm1[i+1];
            perm1[r] = p0;
            if (--count[r] > 0) break;
            r++;
        }
    }
}
int main(void) { fannkuch(10); return 0; }
