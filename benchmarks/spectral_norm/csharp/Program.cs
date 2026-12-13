
using System;
class Program {
    static double EvalA(int i, int j) { int ij = i + j; return 1.0 / (ij * (ij + 1) / 2 + i + 1); }
    static void EvalAu(double[] u, double[] au) {
        for (int i = 0; i < au.Length; i++) { double s = 0; for (int j = 0; j < u.Length; j++) s += EvalA(i, j) * u[j]; au[i] = s; }
    }
    static void EvalAtu(double[] u, double[] au) {
        for (int i = 0; i < au.Length; i++) { double s = 0; for (int j = 0; j < u.Length; j++) s += EvalA(j, i) * u[j]; au[i] = s; }
    }
    static void Main() {
        int n = 2000;
        double[] u = new double[n], v = new double[n], t = new double[n];
        for (int i = 0; i < n; i++) u[i] = 1.0;
        for (int i = 0; i < 10; i++) { EvalAu(u, t); EvalAtu(t, v); EvalAu(v, t); EvalAtu(t, u); }
        double vBv = 0, vv = 0;
        for (int i = 0; i < n; i++) { vBv += u[i]*v[i]; vv += v[i]*v[i]; }
        Console.WriteLine($"{Math.Sqrt(vBv / vv):F9}");
    }
}
