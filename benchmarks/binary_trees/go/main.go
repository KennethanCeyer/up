
package main
import "fmt"
type Node struct { l, r *Node }
func makeTree(d int) *Node {
    if d == 0 { return &Node{} }
    return &Node{makeTree(d-1), makeTree(d-1)}
}
func checkTree(n *Node) int {
    if n.l == nil { return 1 }
    return 1 + checkTree(n.l) + checkTree(n.r)
}
func main() {
    minD, maxD := 4, 16
    stD := maxD + 1
    fmt.Printf("stretch tree of depth %d\t check: %d\n", stD, checkTree(makeTree(stD)))
    ll := makeTree(maxD)
    for d := minD; d <= maxD; d += 2 {
        iters := 1 << (maxD - d + minD)
        chk := 0
        for i := 0; i < iters; i++ { chk += checkTree(makeTree(d)) }
        fmt.Printf("%d\t trees of depth %d\t check: %d\n", iters, d, chk)
    }
    fmt.Printf("long lived tree of depth %d\t check: %d\n", maxD, checkTree(ll))
}
