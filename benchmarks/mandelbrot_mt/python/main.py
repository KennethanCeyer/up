
import threading
def chunk(y0, y1, size, out, idx):
    inv = 2.0 / size
    chk = 0
    for y in range(y0, y1):
        ci = y * inv - 1.0
        byte_acc = 0; bit_num = 0
        for x in range(size):
            cr = x * inv - 1.5
            zr = zi = tr = ti = 0.0
            i = 0
            while i < 50 and tr + ti <= 4.0:
                zi = 2.0 * zr * zi + ci
                zr = tr - ti + cr
                tr = zr * zr; ti = zi * zi
                i += 1
            byte_acc <<= 1
            if tr + ti <= 4.0: byte_acc |= 1
            bit_num += 1
            if bit_num == 8:
                chk = (chk * 31 + byte_acc) & 2147483647
                byte_acc = 0; bit_num = 0
        if bit_num > 0:
            byte_acc <<= (8 - bit_num)
            chk = (chk * 31 + byte_acc) & 2147483647
    out[idx] = chk
sz = 4000; q = sz // 4
out = [0]*4
ths = [threading.Thread(target=chunk, args=(i*q, (i+1)*q, sz, out, i)) for i in range(4)]
for t in ths: t.start()
for t in ths: t.join()
print(out[0] ^ out[1] ^ out[2] ^ out[3])
