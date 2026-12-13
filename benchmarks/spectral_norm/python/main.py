
import math
def eval_au(n, u, au):
    for i in range(n):
        s = 0.0
        for j in range(n):
            ij = i + j
            s += u[j] / ((ij * (ij + 1) >> 1) + i + 1)
        au[i] = s
def eval_atu(n, u, au):
    for i in range(n):
        s = 0.0
        for j in range(n):
            ij = i + j
            s += u[j] / ((ij * (ij + 1) >> 1) + j + 1)
        au[i] = s
def main():
    n = 2000
    u = [1.0]*n; v = [0.0]*n; t = [0.0]*n
    for _ in range(10):
        eval_au(n, u, t); eval_atu(n, t, v); eval_au(n, v, t); eval_atu(n, t, u)
    vBv = sum(u[i]*v[i] for i in range(n))
    vv = sum(v[i]*v[i] for i in range(n))
    print(f"{math.sqrt(vBv/vv):.9f}")
main()
