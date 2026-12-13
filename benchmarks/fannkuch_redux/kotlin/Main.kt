
fun main() {
    val n = 10
    val perm = IntArray(n); val perm1 = IntArray(n) { it }; val count = IntArray(n)
    var maxFlips = 0; var checksum = 0; var permCount = 0; var r = n
    while (true) {
        while (r != 1) { count[r-1] = r; r-- }
        for (i in 0 until n) perm[i] = perm1[i]
        var flips = 0; var k = perm[0]
        while (k != 0) {
            val k2 = (k + 1) shr 1
            for (i in 0 until k2) { val t = perm[i]; perm[i] = perm[k-i]; perm[k-i] = t }
            flips++; k = perm[0]
        }
        if (flips > maxFlips) maxFlips = flips
        checksum += if ((permCount and 1) == 0) flips else -flips
        permCount++
        while (true) {
            if (r == n) { println("$checksum\nPfannkuchen($n) = $maxFlips"); return }
            val p0 = perm1[0]
            for (i in 0 until r) perm1[i] = perm1[i+1]
            perm1[r] = p0
            count[r]--
            if (count[r] > 0) break
            r++
        }
    }
}
