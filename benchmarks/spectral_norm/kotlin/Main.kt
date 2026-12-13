
import kotlin.math.sqrt
fun evalA(i: Int, j: Int): Double { val ij = i + j; return 1.0 / (ij * (ij + 1) / 2 + i + 1) }
fun evalAu(u: DoubleArray, au: DoubleArray) {
    for (i in au.indices) { var s = 0.0; for (j in u.indices) s += evalA(i, j) * u[j]; au[i] = s }
}
fun evalAtu(u: DoubleArray, au: DoubleArray) {
    for (i in au.indices) { var s = 0.0; for (j in u.indices) s += evalA(j, i) * u[j]; au[i] = s }
}
fun main() {
    val n = 2000
    val u = DoubleArray(n) { 1.0 }; val v = DoubleArray(n); val t = DoubleArray(n)
    for (i in 0 until 10) { evalAu(u, t); evalAtu(t, v); evalAu(v, t); evalAtu(t, u) }
    var vBv = 0.0; var vv = 0.0
    for (i in 0 until n) { vBv += u[i]*v[i]; vv += v[i]*v[i] }
    println("%.9f".format(sqrt(vBv / vv)))
}
