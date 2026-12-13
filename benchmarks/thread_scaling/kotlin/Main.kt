import java.util.concurrent.Executors
import java.util.concurrent.Future
fun taskWork(id: Long): Long {
    var acc = 0L
    for (j in 0L until 200L) acc += ((id * 31L + j) xor (j * 7L)) and 1023L
    return acc
}
fun main(args: Array<String>) {
    val n = args[0].toInt()
    val exec = Executors.newVirtualThreadPerTaskExecutor()
    val futs = ArrayList<Future<Long>>(n)
    for (i in 0 until n) {
        val id = i.toLong()
        futs.add(exec.submit<Long> { taskWork(id) })
    }
    var tot = 0L
    for (f in futs) tot += f.get()
    exec.close()
    println(tot)
}
