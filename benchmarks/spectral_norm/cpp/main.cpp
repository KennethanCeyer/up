
#include <cmath>
#include <cstdio>
#include <cstdlib>
static inline double evalA(int i, int j) { int ij = i + j; return 1.0 / (ij * (ij + 1) / 2 + i + 1); }
static void evalAu(int n, const double *u, double *au) {
    for (int i = 0; i < n; i++) { double s = 0; for (int j = 0; j < n; j++) s += evalA(i, j) * u[j]; au[i] = s; }
}
static void evalAtu(int n, const double *u, double *au) {
    for (int i = 0; i < n; i++) { double s = 0; for (int j = 0; j < n; j++) s += evalA(j, i) * u[j]; au[i] = s; }
}
int main(void) {
    int n = 2000;
    double *u = (double*)malloc(n*sizeof(double)), *v = (double*)calloc(n,sizeof(double)), *t = (double*)calloc(n,sizeof(double));
    for (int i = 0; i < n; i++) u[i] = 1.0;
    for (int i = 0; i < 10; i++) { evalAu(n,u,t); evalAtu(n,t,v); evalAu(n,v,t); evalAtu(n,t,u); }
    double vBv = 0, vv = 0;
    for (int i = 0; i < n; i++) { vBv += u[i]*v[i]; vv += v[i]*v[i]; }
    printf("%.9f\n", sqrt(vBv / vv));
    free(u); free(v); free(t);
    return 0;
}
