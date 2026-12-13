
using System;
using System.Threading.Tasks;
class Program {
    static long Chunk(int y0, int y1, int size) {
        double inv = 2.0 / size;
        long chk = 0;
        for (int y = y0; y < y1; y++) {
            double ci = y * inv - 1.0;
            long byteAcc = 0; int bitNum = 0;
            for (int x = 0; x < size; x++) {
                double cr = x * inv - 1.5;
                double zr = 0, zi = 0, tr = 0, ti = 0;
                for (int i = 0; i < 50 && tr + ti <= 4.0; i++) {
                    zi = 2.0 * zr * zi + ci;
                    zr = tr - ti + cr;
                    tr = zr * zr; ti = zi * zi;
                }
                byteAcc <<= 1;
                if (tr + ti <= 4.0) byteAcc |= 1;
                if (++bitNum == 8) { chk = (chk * 31 + byteAcc) & 2147483647; byteAcc = 0; bitNum = 0; }
            }
            if (bitNum > 0) { byteAcc <<= (8 - bitNum); chk = (chk * 31 + byteAcc) & 2147483647; }
        }
        return chk;
    }
    static void Main() {
        int sz = 4000, q = sz / 4;
        var tasks = new Task<long>[4];
        for (int i = 0; i < 4; i++) { int idx = i; tasks[i] = Task.Run(() => Chunk(idx*q, (idx+1)*q, sz)); }
        Task.WaitAll(tasks);
        Console.WriteLine(tasks[0].Result ^ tasks[1].Result ^ tasks[2].Result ^ tasks[3].Result);
    }
}
