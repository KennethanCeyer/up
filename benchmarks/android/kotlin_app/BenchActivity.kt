package dev.uplang.bench.kotlin

import android.app.Activity
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.util.Log
import android.util.TypedValue
import android.view.Choreographer
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.CheckBox
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.ScrollView
import android.widget.TextView
import java.util.Arrays
import java.util.Locale
import kotlin.math.roundToInt
import kotlin.math.sqrt

data class TodoItem(
    val id: Long,
    val title: String,
    var done: Boolean,
    val priority: Int
)

class BNode(val left: BNode?, val right: BNode?)

class BenchActivity : Activity() {
    companion object {
        private const val TAG = "KotlinBench"
    }

    private lateinit var rootHost: FrameLayout
    private val items = ArrayList<TodoItem>(160)
    private var filter: String = "all"
    private var step: Long = 0
    private var checksum: Long = 0
    private var lastComputeSummary: String = ""

    private fun dp(v: Int): Int =
        TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_DIP, v.toFloat(), resources.displayMetrics).roundToInt()

    private fun boxDrawable(fill: Int, stroke: Int, radiusDp: Int): GradientDrawable {
        val d = GradientDrawable()
        d.setColor(fill)
        if (stroke != 0) d.setStroke(dp(1), stroke)
        if (radiusDp > 0) d.cornerRadius = dp(radiusDp).toFloat()
        return d
    }

    private fun resetState() {
        items.clear()
        for (i in 0 until 50) {
            items.add(TodoItem((i + 1).toLong(), "Task #${i + 1}", (i % 3) == 0, i % 3))
        }
        filter = "all"
        step = 0
        checksum = 0
        lastComputeSummary = ""
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        rootHost = FrameLayout(this)
        rootHost.layoutParams = FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT
        )
        setContentView(rootHost)

        val t0 = System.nanoTime()
        resetState()
        renderUi()
        val ms = (System.nanoTime() - t0) / 1_000_000L
        Log.i(TAG, "init complete | renderMs=$ms")
        maybeRunBench()
    }

    private fun renderUi() {
        val total = items.size
        var doneCnt = 0
        for (i in 0 until total) {
            if (items[i].done) doneCnt++
        }
        val activeCnt = total - doneCnt
        val pct = if (total > 0) (doneCnt * 100) / total else 0

        rootHost.removeAllViews()
        rootHost.setBackgroundColor(0xFFFFFFFF.toInt())

        val outer = LinearLayout(this)
        outer.orientation = LinearLayout.VERTICAL
        outer.layoutParams = FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            ViewGroup.LayoutParams.MATCH_PARENT
        )

        // Header bar
        val header = TextView(this)
        header.text = "Kotlin Bench TODO"
        header.setTextSize(TypedValue.COMPLEX_UNIT_SP, 18f)
        header.setTypeface(Typeface.SANS_SERIF, Typeface.BOLD)
        header.setTextColor(0xFF000000.toInt())
        header.setPadding(dp(16), dp(16), dp(16), dp(12))
        outer.addView(header)

        val content = LinearLayout(this)
        content.orientation = LinearLayout.VERTICAL
        content.setPadding(dp(16), dp(8), dp(16), dp(16))

        // Summary card
        val card = LinearLayout(this)
        card.orientation = LinearLayout.VERTICAL
        card.background = boxDrawable(0xFFF7F7F7.toInt(), 0xFFE2E2E2.toInt(), 8)
        card.setPadding(dp(14), dp(14), dp(14), dp(14))

        val sumTv = TextView(this)
        sumTv.text = "Total: $total | Active: $activeCnt | Done: $doneCnt"
        sumTv.setTextSize(TypedValue.COMPLEX_UNIT_SP, 16f)
        sumTv.setTypeface(Typeface.SANS_SERIF, Typeface.BOLD)
        sumTv.setTextColor(0xFF000000.toInt())
        card.addView(sumTv)

        val prog = ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal)
        prog.max = 100
        prog.progress = pct
        val plp = LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(8))
        plp.topMargin = dp(8)
        card.addView(prog, plp)

        if (lastComputeSummary.isNotEmpty()) {
            val compTv = TextView(this)
            compTv.text = lastComputeSummary
            compTv.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12f)
            compTv.setTextColor(0xFF525252.toInt())
            card.addView(compTv)
        }
        content.addView(card)

        // Filter chips row
        val chipRow = LinearLayout(this)
        chipRow.orientation = LinearLayout.HORIZONTAL
        val crLp = LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT)
        crLp.topMargin = dp(12)
        crLp.bottomMargin = dp(12)
        for ((lbl, key) in listOf("All" to "all", "Active" to "active", "Done" to "done")) {
            val selected = filter == key
            val b = Button(this)
            b.text = lbl
            b.isAllCaps = false
            b.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13f)
            b.setTextColor(if (selected) 0xFFFFFFFF.toInt() else 0xFF000000.toInt())
            b.background = boxDrawable(
                if (selected) 0xFF000000.toInt() else 0xFFF7F7F7.toInt(),
                0xFFE2E2E2.toInt(),
                16
            )
            b.setPadding(dp(12), dp(6), dp(12), dp(6))
            b.setOnClickListener {
                filter = key
                renderUi()
            }
            val blp = LinearLayout.LayoutParams(ViewGroup.LayoutParams.WRAP_CONTENT, dp(36))
            blp.rightMargin = dp(8)
            chipRow.addView(b, blp)
        }
        content.addView(chipRow, crLp)

        // Scrollable item list
        val scroll = ScrollView(this)
        val listCol = LinearLayout(this)
        listCol.orientation = LinearLayout.VERTICAL
        for (i in 0 until total) {
            val item = items[i]
            val show = when (filter) {
                "all" -> true
                "active" -> !item.done
                else -> item.done
            }
            if (!show) continue
            val row = LinearLayout(this)
            row.orientation = LinearLayout.HORIZONTAL
            row.gravity = Gravity.CENTER_VERTICAL
            row.setPadding(dp(8), dp(8), dp(8), dp(8))

            val cb = CheckBox(this)
            cb.text = item.title
            cb.isChecked = item.done
            cb.setTextColor(0xFF000000.toInt())
            cb.setOnClickListener {
                item.done = !item.done
                renderUi()
            }
            val cblp = LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
            row.addView(cb, cblp)

            val badge = TextView(this)
            badge.text = when (item.priority) {
                0 -> "Low"
                1 -> "Med"
                else -> "High"
            }
            badge.setTextSize(TypedValue.COMPLEX_UNIT_SP, 11f)
            badge.setTextColor(0xFF000000.toInt())
            badge.background = boxDrawable(0xFFEEEEEE.toInt(), 0xFFE2E2E2.toInt(), 4)
            badge.setPadding(dp(8), dp(2), dp(8), dp(2))
            row.addView(badge)

            listCol.addView(row)
        }
        scroll.addView(listCol)
        content.addView(scroll, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f))
        outer.addView(content, LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f))
        rootHost.addView(outer)
    }

    private fun runUiStep() {
        val k = step
        val newId = 51L + k
        items.add(TodoItem(newId, "Bench Task #$newId", false, (k % 3L).toInt()))
        val n = items.size.toLong()
        val tIdx = ((k * 7L) % n).toInt()
        items[tIdx].done = !items[tIdx].done
        filter = when ((k % 3L).toInt()) {
            0 -> "all"
            1 -> "active"
            else -> "done"
        }
        var doneCnt = 0L
        var visCnt = 0L
        for (i in 0 until items.size) {
            val itItem = items[i]
            if (itItem.done) doneCnt++
            val show = when (filter) {
                "all" -> true
                "active" -> !itItem.done
                else -> itItem.done
            }
            if (show) visCnt++
        }
        val activeCnt = n - doneCnt
        checksum = (checksum * 31L + n * 7L + activeCnt * 13L + doneCnt * 17L + visCnt * 23L) and 2147483647L
        step++
    }

    private fun benchNbody(steps: Int): Double {
        val pi = 3.141592653589793
        val solarMass = 4.0 * pi * pi
        val daysPerYear = 365.24

        val x = doubleArrayOf(0.0, 4.84143144246472090, 8.34336671824457987, 12.8943695621391310, 15.3796971148509165)
        val y = doubleArrayOf(0.0, -1.16032004402742839, 4.12479856412430479, -15.1111514016986312, -25.9193146099879641)
        val z = doubleArrayOf(0.0, -0.103622044471123109, -0.403523417114321381, -0.223307578892655734, 0.179258772950371181)
        val vx = doubleArrayOf(0.0, 1.66007664274403694e-03 * daysPerYear, -2.76742510726862411e-03 * daysPerYear, 2.96460137564761618e-03 * daysPerYear, 2.68067772490389322e-03 * daysPerYear)
        val vy = doubleArrayOf(0.0, 7.69901118419740425e-03 * daysPerYear, 4.99852801234917238e-03 * daysPerYear, 2.37847173959480950e-03 * daysPerYear, 1.62824170038242295e-03 * daysPerYear)
        val vz = doubleArrayOf(0.0, -6.90460016972063023e-05 * daysPerYear, 2.30417297573763929e-05 * daysPerYear, -2.96589568540237556e-05 * daysPerYear, -9.51592254519715870e-05 * daysPerYear)
        val mass = doubleArrayOf(solarMass, 9.54791938424326609e-04 * solarMass, 2.85885980666130812e-04 * solarMass, 4.36624404335156298e-05 * solarMass, 5.15138902046611451e-05 * solarMass)

        var px = 0.0
        var py = 0.0
        var pz = 0.0
        for (i in 0 until 5) {
            px += vx[i] * mass[i]
            py += vy[i] * mass[i]
            pz += vz[i] * mass[i]
        }
        vx[0] = -px / solarMass
        vy[0] = -py / solarMass
        vz[0] = -pz / solarMass

        val dt = 0.01
        for (s in 0 until steps) {
            for (i in 0 until 5) {
                for (j in i + 1 until 5) {
                    val dx = x[i] - x[j]
                    val dy = y[i] - y[j]
                    val dz = z[i] - z[j]
                    val d2 = dx * dx + dy * dy + dz * dz
                    val mag = dt / (d2 * sqrt(d2))
                    val mi = mass[i] * mag
                    val mj = mass[j] * mag
                    vx[i] -= dx * mj
                    vy[i] -= dy * mj
                    vz[i] -= dz * mj
                    vx[j] += dx * mi
                    vy[j] += dy * mi
                    vz[j] += dz * mi
                }
            }
            for (i in 0 until 5) {
                x[i] += dt * vx[i]
                y[i] += dt * vy[i]
                z[i] += dt * vz[i]
            }
        }

        var e = 0.0
        for (i in 0 until 5) {
            e += 0.5 * mass[i] * (vx[i] * vx[i] + vy[i] * vy[i] + vz[i] * vz[i])
            for (j in i + 1 until 5) {
                val dx = x[i] - x[j]
                val dy = y[i] - y[j]
                val dz = z[i] - z[j]
                e -= (mass[i] * mass[j]) / sqrt(dx * dx + dy * dy + dz * dz)
            }
        }
        return e
    }

    private fun makeBTree(depth: Int): BNode {
        if (depth <= 0) return BNode(null, null)
        return BNode(makeBTree(depth - 1), makeBTree(depth - 1))
    }

    private fun checkBTree(n: BNode?): Long {
        if (n == null) return 0L
        if (n.left == null) return 1L
        return 1L + checkBTree(n.left) + checkBTree(n.right)
    }

    private fun benchBinaryTrees(maxDepth: Int): Long {
        val stretchDepth = maxDepth + 1
        var totalCheck = checkBTree(makeBTree(stretchDepth))
        val longLived = makeBTree(maxDepth)
        var d = 4
        while (d <= maxDepth) {
            val iters = 1 shl (maxDepth - d + 4)
            var c = 0L
            for (i in 0 until iters) {
                c += checkBTree(makeBTree(d))
            }
            totalCheck += c
            d += 2
        }
        totalCheck += checkBTree(longLived)
        return totalCheck
    }

    private fun benchTodoJson(cycles: Int): Long {
        var acc = 0L
        for (c in 0 until cycles) {
            val sb = StringBuilder(2400)
            sb.append('[')
            var doneCnt = 0L
            for (i in 0 until 50) {
                if (i > 0) sb.append(',')
                val isDone = ((i + c) % 3) == 0
                if (isDone) doneCnt++
                sb.append("{\"id\":")
                sb.append(i + 1)
                sb.append(",\"title\":\"Task #")
                sb.append(i + 1)
                sb.append("\",\"done\":")
                sb.append(if (isDone) "true" else "false")
                sb.append('}')
            }
            sb.append(']')
            val s = sb.toString()
            acc = (acc * 31L + s.length.toLong() + doneCnt) and 2147483647L
        }
        return acc
    }

    private fun runComputeOnce(): String {
        val t0 = System.nanoTime()
        val nb = benchNbody(500000)
        val t1 = System.nanoTime()
        val bt = benchBinaryTrees(14)
        val t2 = System.nanoTime()
        val tj = benchTodoJson(2000)
        val t3 = System.nanoTime()
        val nbMs = (t1 - t0) / 1_000_000.0
        val btMs = (t2 - t1) / 1_000_000.0
        val tjMs = (t3 - t2) / 1_000_000.0
        val totMs = (t3 - t0) / 1_000_000.0
        return String.format(
            Locale.US,
            "BENCH_COMPUTE|nbody_ms=%.2f|trees_ms=%.2f|json_ms=%.2f|total_ms=%.2f|energy=%.9f|trees_chk=%d|json_chk=%d",
            nbMs, btMs, tjMs, totMs, nb, bt, tj
        )
    }

    private fun maybeRunBench() {
        val mode = intent?.getStringExtra("bench") ?: return
        if (mode == "ui") {
            val totalFrames = 100
            val frameMs = DoubleArray(totalFrames)
            var idx = 0
            Choreographer.getInstance().postFrameCallback(object : Choreographer.FrameCallback {
                override fun doFrame(frameTimeNanos: Long) {
                    val k = idx
                    val t0 = System.nanoTime()
                    runUiStep()
                    renderUi()
                    val t1 = System.nanoTime()
                    frameMs[k] = (t1 - t0) / 1_000_000.0
                    idx++
                    if (idx < totalFrames) {
                        Choreographer.getInstance().postFrameCallback(this)
                    } else {
                        Arrays.sort(frameMs)
                        var sum = 0.0
                        for (v in frameMs) sum += v
                        val avg = sum / totalFrames
                        val med = (frameMs[49] + frameMs[50]) / 2.0
                        val p95 = frameMs[94]
                        Log.i(
                            TAG,
                            String.format(
                                Locale.US,
                                "BENCH_UI|frames=%d|build_median_ms=%.3f|build_p95_ms=%.3f|build_avg_ms=%.3f|checksum=%d|memLive=0",
                                totalFrames, med, p95, avg, checksum
                            )
                        )
                    }
                }
            })
        } else if (mode == "compute") {
            rootHost.post {
                var last = runComputeOnce()
                val runs = 5
                val nb = DoubleArray(runs)
                val bt = DoubleArray(runs)
                val js = DoubleArray(runs)
                val tot = DoubleArray(runs)
                for (r in 0 until runs) {
                    last = runComputeOnce()
                    for (part in last.split("|")) {
                        when {
                            part.startsWith("nbody_ms=") -> nb[r] = part.substring(9).toDouble()
                            part.startsWith("trees_ms=") -> bt[r] = part.substring(9).toDouble()
                            part.startsWith("json_ms=") -> js[r] = part.substring(8).toDouble()
                            part.startsWith("total_ms=") -> tot[r] = part.substring(9).toDouble()
                        }
                    }
                }
                Arrays.sort(nb); Arrays.sort(bt); Arrays.sort(js); Arrays.sort(tot)
                lastComputeSummary = last
                Log.i(
                    TAG,
                    String.format(
                        Locale.US,
                        "BENCH_COMPUTE_MEDIAN|nbody_ms=%.2f|trees_ms=%.2f|json_ms=%.2f|total_ms=%.2f|memLive=0|raw=%s",
                        nb[2], bt[2], js[2], tot[2], last
                    )
                )
            }
        }
    }
}
