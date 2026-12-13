
def make(d):
    return (None, None) if d == 0 else (make(d-1), make(d-1))
def check(n):
    l, r = n
    return 1 if l is None else 1 + check(l) + check(r)
def main():
    minD, maxD = 4, 16
    stD = maxD + 1
    print(f"stretch tree of depth {stD}\t check: {check(make(stD))}")
    ll = make(maxD)
    for d in range(minD, maxD + 1, 2):
        iters = 1 << (maxD - d + minD)
        chk = sum(check(make(d)) for _ in range(iters))
        print(f"{iters}\t trees of depth {d}\t check: {chk}")
    print(f"long lived tree of depth {maxD}\t check: {check(ll)}")
main()
