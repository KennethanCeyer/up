
class Node(val l: Node?, val r: Node?)
fun make(d: Int): Node = if (d == 0) Node(null, null) else Node(make(d-1), make(d-1))
fun check(n: Node): Int = if (n.l == null) 1 else 1 + check(n.l) + check(n.r!!)
fun main() {
    val minD = 4; val maxD = 16; val stD = maxD + 1
    println("stretch tree of depth $stD\t check: ${check(make(stD))}")
    val ll = make(maxD)
    var d = minD
    while (d <= maxD) {
        val iters = 1 shl (maxD - d + minD)
        var chk = 0
        for (i in 0 until iters) chk += check(make(d))
        println("$iters\t trees of depth $d\t check: $chk")
        d += 2
    }
    println("long lived tree of depth $maxD\t check: ${check(ll)}")
}
