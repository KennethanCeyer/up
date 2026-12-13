
#[inline(always)]
fn eval_a(i: usize, j: usize) -> f64 { let ij = i + j; 1.0 / ((ij * (ij + 1) / 2 + i + 1) as f64) }
fn eval_au(u: &[f64], au: &mut [f64]) {
    for (i, out) in au.iter_mut().enumerate() {
        let mut s = 0.0;
        for (j, &uj) in u.iter().enumerate() { s += eval_a(i, j) * uj; }
        *out = s;
    }
}
fn eval_atu(u: &[f64], au: &mut [f64]) {
    for (i, out) in au.iter_mut().enumerate() {
        let mut s = 0.0;
        for (j, &uj) in u.iter().enumerate() { s += eval_a(j, i) * uj; }
        *out = s;
    }
}
fn main() {
    let n = 2000;
    let mut u = vec![1.0; n]; let mut v = vec![0.0; n]; let mut t = vec![0.0; n];
    for _ in 0..10 { eval_au(&u, &mut t); eval_atu(&t, &mut v); eval_au(&v, &mut t); eval_atu(&t, &mut u); }
    let (mut vbv, mut vv) = (0.0, 0.0);
    for i in 0..n { vbv += u[i]*v[i]; vv += v[i]*v[i]; }
    println!("{:.9}", (vbv / vv).sqrt());
}
