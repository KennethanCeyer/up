
fun chunk(y0: Int, y1: Int, size: Int): Long {
    val inv = 2.0 / size.toDouble()
    var chk = 0L
    for (y in y0 until y1) {
        val ci = y.toDouble() * inv - 1.0
        var byteAcc = 0L; var bitNum = 0
        for (x in 0 until size) {
            val cr = x.toDouble() * inv - 1.5
            var zr = 0.0; var zi = 0.0; var tr = 0.0; var ti = 0.0
            var i = 0
            while (i < 50 && tr + ti <= 4.0) {
                zi = 2.0 * zr * zi + ci
                zr = tr - ti + cr
                tr = zr * zr; ti = zi * zi
                i++
            }
            byteAcc = byteAcc shl 1
            if (tr + ti <= 4.0) byteAcc = byteAcc or 1L
            bitNum++
            if (bitNum == 8) { chk = (chk * 31L + byteAcc) and 2147483647L; byteAcc = 0L; bitNum = 0 }
        }
        if (bitNum > 0) { byteAcc = byteAcc shl (8 - bitNum); chk = (chk * 31L + byteAcc) and 2147483647L }
    }
    return chk
}
fun main() {
    val sz = 4000; val q = sz / 4
    val r = LongArray(4)
    val threads = Array(4) { i -> Thread { r[i] = chunk(i*q, (i+1)*q, sz) } }
    for (t in threads) t.start()
    for (t in threads) t.join()
    println(r[0] xor r[1] xor r[2] xor r[3])
}
