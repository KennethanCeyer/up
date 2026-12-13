use std::env;
use std::thread;
fn task_work(id: i64) -> i64 {
    let mut acc: i64 = 0;
    for j in 0..200i64 { acc += ((id * 31 + j) ^ (j * 7)) & 1023; }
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
