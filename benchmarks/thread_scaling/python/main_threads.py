import sys, threading
def task_work(idx, out):
    x = (idx * 2654435761 + 1013904223) & 2147483647
    acc = 0
    for _ in range(2000):
        x = ((x * 1103515245 + 12345) ^ (x >> 13)) & 2147483647
        acc += x & 1023
    out[idx] = acc

n = int(sys.argv[1])
out = [0] * n
ts = [threading.Thread(target=task_work, args=(i, out)) for i in range(n)]
for t in ts: t.start()
for t in ts: t.join()
print(sum(out))
