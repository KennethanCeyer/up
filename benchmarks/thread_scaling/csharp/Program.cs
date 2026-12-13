using System;
using System.Threading.Tasks;
class Program {
    static long TaskWork(long id) {
        long x = (id * 2654435761L + 1013904223L) & 2147483647L;
        long acc = 0;
        for (long j = 0; j < 2000; j++) {
            x = ((x * 1103515245L + 12345L) ^ (x >> 13)) & 2147483647L;
            acc += x & 1023L;
        }
        return acc;
    }
    static void Main(string[] args) {
        int n = int.Parse(args[0]);
        var tasks = new Task<long>[n];
        for (int i = 0; i < n; i++) {
            long id = i;
            tasks[i] = Task.Run(() => TaskWork(id));
        }
        Task.WaitAll(tasks);
        long tot = 0;
        for (int i = 0; i < n; i++) tot += tasks[i].Result;
        Console.WriteLine(tot);
    }
}
