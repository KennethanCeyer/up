
use std::thread;
fn chunk(y0: usize, y1: usize, size: usize) -> i64 {
    let inv = 2.0 / (size as f64);
    let mut chk: i64 = 0;
    for y in y0..y1 {
        let ci = (y as f64) * inv - 1.0;
        let mut byte_acc: i64 = 0; let mut bit_num = 0;
        for x in 0..size {
            let cr = (x as f64) * inv - 1.5;
            let (mut zr, mut zi, mut tr, mut ti) = (0.0, 0.0, 0.0, 0.0);
            let mut i = 0;
            while i < 50 && tr + ti <= 4.0 {
                zi = 2.0 * zr * zi + ci;
                zr = tr - ti + cr;
                tr = zr * zr; ti = zi * zi;
                i += 1;
            }
            byte_acc <<= 1;
            if tr + ti <= 4.0 { byte_acc |= 1; }
            bit_num += 1;
            if bit_num == 8 { chk = (chk * 31 + byte_acc) & 2147483647; byte_acc = 0; bit_num = 0; }
        }
        if bit_num > 0 { byte_acc <<= 8 - bit_num; chk = (chk * 31 + byte_acc) & 2147483647; }
    }
    chk
}
fn main() {
    let sz = 4000; let q = sz / 4;
    let handles: Vec<_> = (0..4).map(|i| thread::spawn(move || chunk(i*q, (i+1)*q, sz))).collect();
    let res: i64 = handles.into_iter().map(|h| h.join().unwrap()).fold(0, |a, b| a ^ b);
    println!("{}", res);
}
