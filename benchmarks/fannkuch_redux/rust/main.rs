
fn fannkuch(n: usize) {
    let mut perm = vec![0usize; n]; let mut perm1: Vec<usize> = (0..n).collect(); let mut count = vec![0usize; n];
    let (mut max_flips, mut checksum, mut perm_count, mut r) = (0i32, 0i32, 0usize, n);
    loop {
        while r != 1 { count[r-1] = r; r -= 1; }
        perm.copy_from_slice(&perm1);
        let mut flips = 0i32; let mut k = perm[0];
        while k != 0 {
            let k2 = (k + 1) >> 1;
            for i in 0..k2 { perm.swap(i, k - i); }
            flips += 1; k = perm[0];
        }
        if flips > max_flips { max_flips = flips; }
        if perm_count & 1 == 0 { checksum += flips; } else { checksum -= flips; }
        perm_count += 1;
        loop {
            if r == n { println!("{}\nPfannkuchen({}) = {}", checksum, n, max_flips); return; }
            let p0 = perm1[0];
            for i in 0..r { perm1[i] = perm1[i+1]; }
            perm1[r] = p0;
            count[r] -= 1;
            if count[r] > 0 { break; }
            r += 1;
        }
    }
}
fn main() { fannkuch(10); }
