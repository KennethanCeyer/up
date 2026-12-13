
import kotlin.math.sqrt
const val PI = 3.141592653589793
const val SM = 4.0 * PI * PI
const val DPY = 365.24
class Body(var x: Double, var y: Double, var z: Double, var vx: Double, var vy: Double, var vz: Double, val mass: Double)
fun offset(b: Array<Body>) {
    var px = 0.0; var py = 0.0; var pz = 0.0
    for (bi in b) { px += bi.vx * bi.mass; py += bi.vy * bi.mass; pz += bi.vz * bi.mass }
    b[0].vx = -px / SM; b[0].vy = -py / SM; b[0].vz = -pz / SM
}
fun advance(b: Array<Body>, dt: Double) {
    val n = b.size
    for (i in 0 until n) {
        val bi = b[i]
        for (j in i + 1 until n) {
            val bj = b[j]
            val dx = bi.x - bj.x; val dy = bi.y - bj.y; val dz = bi.z - bj.z
            val dSq = dx*dx + dy*dy + dz*dz
            val mag = dt / (dSq * sqrt(dSq))
            bi.vx -= dx * bj.mass * mag; bi.vy -= dy * bj.mass * mag; bi.vz -= dz * bj.mass * mag
            bj.vx += dx * bi.mass * mag; bj.vy += dy * bi.mass * mag; bj.vz += dz * bi.mass * mag
        }
    }
    for (bi in b) { bi.x += dt * bi.vx; bi.y += dt * bi.vy; bi.z += dt * bi.vz }
}
fun energy(b: Array<Body>): Double {
    var e = 0.0
    for (i in b.indices) {
        val bi = b[i]
        e += 0.5 * bi.mass * (bi.vx*bi.vx + bi.vy*bi.vy + bi.vz*bi.vz)
        for (j in i + 1 until b.size) {
            val bj = b[j]
            val dx = bi.x - bj.x; val dy = bi.y - bj.y; val dz = bi.z - bj.z
            e -= (bi.mass * bj.mass) / sqrt(dx*dx + dy*dy + dz*dz)
        }
    }
    return e
}
fun main() {
    val b = arrayOf(
        Body(0.0,0.0,0.0,0.0,0.0,0.0,SM),
        Body(4.84143144246472090e+00,-1.16032004402742839e+00,-1.03622044471123109e-01,1.66007664274403694e-03*DPY,7.69901118419740425e-03*DPY,-6.90460016972063023e-05*DPY,9.54791938424326609e-04*SM),
        Body(8.34336671824457987e+00,4.12479856412430479e+00,-4.03523417114321381e-01,-2.76742510726862411e-03*DPY,4.99852801234917238e-03*DPY,2.30417297573763929e-05*DPY,2.85885980666130812e-04*SM),
        Body(1.28943695621391310e+01,-1.51111514016986312e+01,-2.23307578892655734e-01,2.96460137564761618e-03*DPY,2.37847173959480950e-03*DPY,-2.96589568540237556e-05*DPY,4.36624404335156298e-05*SM),
        Body(1.53796971148509165e+01,-2.59193146099879641e+01,1.79258772950371181e-01,2.68067772490389322e-03*DPY,1.62824170038242295e-03*DPY,-9.51592254519715870e-05*DPY,5.15138902046611451e-05*SM)
    )
    offset(b)
    println("%.9f".format(energy(b)))
    for (i in 0 until 5000000) advance(b, 0.01)
    println("%.9f".format(energy(b)))
}
