using System;
using System.Threading.Tasks;
class Program {
    static long TaskWork(long id) {
        long acc = 0;
        for (long j = 0; j < 200; j++) acc += ((id * 31 + j) ^ (j * 7)) & 1023;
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
