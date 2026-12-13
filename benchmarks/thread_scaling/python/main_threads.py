import sys, threading
def task_work(idx, out):
    acc = 0
    for j in range(200):
        acc += ((idx * 31 + j) ^ (j * 7)) & 1023
    out[idx] = acc

n = int(sys.argv[1])
out = [0] * n
ts = [threading.Thread(target=task_work, args=(i, out)) for i in range(n)]
for t in ts: t.start()
for t in ts: t.join()
print(sum(out))
