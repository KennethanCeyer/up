
def fannkuch(n):
    perm1 = list(range(n)); perm = [0]*n; count = [0]*n
    max_flips = checksum = perm_count = 0; r = n
    while True:
        while r != 1:
            count[r-1] = r; r -= 1
        perm[:] = perm1
        flips = 0; k = perm[0]
        while k:
            perm[:k+1] = perm[k::-1]
            flips += 1; k = perm[0]
        if flips > max_flips: max_flips = flips
        checksum += flips if (perm_count & 1) == 0 else -flips
        perm_count += 1
        while True:
            if r == n:
                print(checksum); print(f"Pfannkuchen({n}) = {max_flips}"); return
            p0 = perm1[0]
            perm1[:r] = perm1[1:r+1]
            perm1[r] = p0
            count[r] -= 1
            if count[r] > 0: break
            r += 1
fannkuch(10)
