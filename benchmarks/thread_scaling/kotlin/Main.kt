import java.util.concurrent.Executors
import java.util.concurrent.Future
fun taskWork(id: Long): Long {
    var x = (id * 2654435761L + 1013904223L) and 2147483647L
    var acc = 0L
    for (j in 0L until 2000L) {
        x = ((x * 1103515245L + 12345L) xor (x shr 13)) and 2147483647L
        acc += x and 1023L
    }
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
