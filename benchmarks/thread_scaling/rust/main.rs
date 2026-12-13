use std::env;
use std::thread;
fn task_work(id: i64) -> i64 {
    let mut x: i64 = (id * 2654435761 + 1013904223) & 2147483647;
    let mut acc: i64 = 0;
    for _ in 0..2000i64 {
        x = ((x * 1103515245 + 12345) ^ (x >> 13)) & 2147483647;
        acc += x & 1023;
    }
    acc
}
fn main() {
    let n: usize = env::args().nth(1).unwrap().parse().unwrap();
    let mut handles = Vec::with_capacity(n);
    for i in 0..n {
        handles.push(thread::spawn(move || task_work(i as i64)));
    }
    let mut tot: i64 = 0;
    for h in handles { tot += h.join().unwrap(); }
    println!("{}", tot);
}
