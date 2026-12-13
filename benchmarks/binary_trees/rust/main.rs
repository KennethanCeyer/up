
struct Node { l: Option<Box<Node>>, r: Option<Box<Node>> }
fn make(d: u32) -> Box<Node> {
    if d == 0 { Box::new(Node{l:None, r:None}) } else { Box::new(Node{l:Some(make(d-1)), r:Some(make(d-1))}) }
}
fn check(n: &Node) -> i32 {
    match (&n.l, &n.r) { (Some(l), Some(r)) => 1 + check(l) + check(r), _ => 1 }
}
fn main() {
    let (min_d, max_d) = (4u32, 16u32);
    let st_d = max_d + 1;
    { let st = make(st_d); println!("stretch tree of depth {}\t check: {}", st_d, check(&st)); }
    let ll = make(max_d);
    let mut d = min_d;
    while d <= max_d {
        let iters = 1 << (max_d - d + min_d);
        let mut chk = 0;
        for _ in 0..iters { let t = make(d); chk += check(&t); }
        println!("{}\t trees of depth {}\t check: {}", iters, d, chk);
        d += 2;
    }
    println!("long lived tree of depth {}\t check: {}", max_d, check(&ll));
}
