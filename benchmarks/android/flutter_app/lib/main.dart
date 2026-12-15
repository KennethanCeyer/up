// Android 4-Stack Benchmark App — Flutter Release (AOT Dart + Material UI)
// Implements the exact shared specification with byte-for-byte parity against `up`, Native C++ NDK, and Kotlin.

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

class TodoItem {
  final int id;
  final String title;
  bool done;
  final int priority;

  TodoItem(this.id, this.title, this.done, this.priority);
}

class BNode {
  final BNode? left;
  final BNode? right;
  BNode(this.left, this.right);
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BenchApp());
}

class BenchApp extends StatelessWidget {
  const BenchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Bench TODO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Colors.black,
          onPrimary: Colors.white,
          surface: Colors.white,
          onSurface: Colors.black,
        ),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const BenchHomePage(),
    );
  }
}

class BenchHomePage extends StatefulWidget {
  const BenchHomePage({super.key});

  @override
  State<BenchHomePage> createState() => _BenchHomePageState();
}

class _BenchHomePageState extends State<BenchHomePage> {
  static const MethodChannel _channel = MethodChannel('dev.uplang.bench.flutter/bench');

  final List<TodoItem> _items = <TodoItem>[];
  String _filter = 'all';
  int _step = 0;
  int _checksum = 0;
  String _lastComputeSummary = '';

  @override
  void initState() {
    super.initState();
    _resetState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('FlutterBench: init complete');
      _maybeRunBench();
    });
  }

  void _resetState() {
    _items.clear();
    for (int i = 0; i < 50; i++) {
      _items.add(TodoItem(i + 1, 'Task #${i + 1}', (i % 3) == 0, i % 3));
    }
    _filter = 'all';
    _step = 0;
    _checksum = 0;
    _lastComputeSummary = '';
  }

  void _runUiStep() {
    final int k = _step;
    final int newId = 51 + k;
    _items.add(TodoItem(newId, 'Bench Task #$newId', false, k % 3));
    final int n = _items.length;
    final int tIdx = (k * 7) % n;
    _items[tIdx].done = !_items[tIdx].done;
    final int fmod = k % 3;
    _filter = fmod == 0 ? 'all' : (fmod == 1 ? 'active' : 'done');
    int doneCnt = 0;
    int visCnt = 0;
    for (int i = 0; i < n; i++) {
      final TodoItem it = _items[i];
      if (it.done) doneCnt++;
      final bool show = _filter == 'all' ? true : (_filter == 'active' ? !it.done : it.done);
      if (show) visCnt++;
    }
    final int activeCnt = n - doneCnt;
    _checksum = (_checksum * 31 + n * 7 + activeCnt * 13 + doneCnt * 17 + visCnt * 23) & 2147483647;
    _step++;
  }

  double _benchNbody(int steps) {
    const double pi = 3.141592653589793;
    const double solarMass = 4.0 * pi * pi;
    const double daysPerYear = 365.24;

    final List<double> x = <double>[0.0, 4.84143144246472090, 8.34336671824457987, 12.8943695621391310, 15.3796971148509165];
    final List<double> y = <double>[0.0, -1.16032004402742839, 4.12479856412430479, -15.1111514016986312, -25.9193146099879641];
    final List<double> z = <double>[0.0, -0.103622044471123109, -0.403523417114321381, -0.223307578892655734, 0.179258772950371181];
    final List<double> vx = <double>[0.0, 1.66007664274403694e-03 * daysPerYear, -2.76742510726862411e-03 * daysPerYear, 2.96460137564761618e-03 * daysPerYear, 2.68067772490389322e-03 * daysPerYear];
    final List<double> vy = <double>[0.0, 7.69901118419740425e-03 * daysPerYear, 4.99852801234917238e-03 * daysPerYear, 2.37847173959480950e-03 * daysPerYear, 1.62824170038242295e-03 * daysPerYear];
    final List<double> vz = <double>[0.0, -6.90460016972063023e-05 * daysPerYear, 2.30417297573763929e-05 * daysPerYear, -2.96589568540237556e-05 * daysPerYear, -9.51592254519715870e-05 * daysPerYear];
    final List<double> mass = <double>[solarMass, 9.54791938424326609e-04 * solarMass, 2.85885980666130812e-04 * solarMass, 4.36624404335156298e-05 * solarMass, 5.15138902046611451e-05 * solarMass];

    double px = 0.0, py = 0.0, pz = 0.0;
    for (int i = 0; i < 5; i++) {
      px += vx[i] * mass[i];
      py += vy[i] * mass[i];
      pz += vz[i] * mass[i];
    }
    vx[0] = -px / solarMass;
    vy[0] = -py / solarMass;
    vz[0] = -pz / solarMass;

    const double dt = 0.01;
    for (int s = 0; s < steps; s++) {
      for (int i = 0; i < 5; i++) {
        for (int j = i + 1; j < 5; j++) {
          final double dx = x[i] - x[j];
          final double dy = y[i] - y[j];
          final double dz = z[i] - z[j];
          final double d2 = dx * dx + dy * dy + dz * dz;
          final double mag = dt / (d2 * math.sqrt(d2));
          final double mi = mass[i] * mag;
          final double mj = mass[j] * mag;
          vx[i] -= dx * mj;
          vy[i] -= dy * mj;
          vz[i] -= dz * mj;
          vx[j] += dx * mi;
          vy[j] += dy * mi;
          vz[j] += dz * mi;
        }
      }
      for (int i = 0; i < 5; i++) {
        x[i] += dt * vx[i];
        y[i] += dt * vy[i];
        z[i] += dt * vz[i];
      }
    }

    double e = 0.0;
    for (int i = 0; i < 5; i++) {
      e += 0.5 * mass[i] * (vx[i] * vx[i] + vy[i] * vy[i] + vz[i] * vz[i]);
      for (int j = i + 1; j < 5; j++) {
        final double dx = x[i] - x[j];
        final double dy = y[i] - y[j];
        final double dz = z[i] - z[j];
        e -= (mass[i] * mass[j]) / math.sqrt(dx * dx + dy * dy + dz * dz);
      }
    }
    return e;
  }

  BNode _makeBTree(int depth) {
    if (depth <= 0) return BNode(null, null);
    return BNode(_makeBTree(depth - 1), _makeBTree(depth - 1));
  }

  int _checkBTree(BNode? n) {
    if (n == null) return 0;
    if (n.left == null) return 1;
    return 1 + _checkBTree(n.left) + _checkBTree(n.right);
  }

  int _benchBinaryTrees(int maxDepth) {
    final int stretchDepth = maxDepth + 1;
    int totalCheck = _checkBTree(_makeBTree(stretchDepth));
    final BNode longLived = _makeBTree(maxDepth);
    for (int d = 4; d <= maxDepth; d += 2) {
      final int iters = 1 << (maxDepth - d + 4);
      int c = 0;
      for (int i = 0; i < iters; i++) {
        c += _checkBTree(_makeBTree(d));
      }
      totalCheck += c;
    }
    totalCheck += _checkBTree(longLived);
    return totalCheck;
  }

  int _benchTodoJson(int cycles) {
    int acc = 0;
    for (int c = 0; c < cycles; c++) {
      final StringBuffer sb = StringBuffer();
      sb.write('[');
      int doneCnt = 0;
      for (int i = 0; i < 50; i++) {
        if (i > 0) sb.write(',');
        final bool isDone = ((i + c) % 3) == 0;
        if (isDone) doneCnt++;
        sb.write('{"id":');
        sb.write(i + 1);
        sb.write(',"title":"Task #');
        sb.write(i + 1);
        sb.write('","done":');
        sb.write(isDone ? 'true' : 'false');
        sb.write('}');
      }
      sb.write(']');
      final String s = sb.toString();
      acc = (acc * 31 + s.length + doneCnt) & 2147483647;
    }
    return acc;
  }

  String _runComputeOnce() {
    final Stopwatch sw = Stopwatch()..start();
    final int t0 = sw.elapsedMicroseconds;
    final double nb = _benchNbody(500000);
    final int t1 = sw.elapsedMicroseconds;
    final int bt = _benchBinaryTrees(14);
    final int t2 = sw.elapsedMicroseconds;
    final int tj = _benchTodoJson(2000);
    final int t3 = sw.elapsedMicroseconds;
    final double nbMs = (t1 - t0) / 1000.0;
    final double btMs = (t2 - t1) / 1000.0;
    final double tjMs = (t3 - t2) / 1000.0;
    final double totMs = (t3 - t0) / 1000.0;
    return 'BENCH_COMPUTE|nbody_ms=${nbMs.toStringAsFixed(2)}|trees_ms=${btMs.toStringAsFixed(2)}|json_ms=${tjMs.toStringAsFixed(2)}|total_ms=${totMs.toStringAsFixed(2)}|energy=${nb.toStringAsFixed(9)}|trees_chk=$bt|json_chk=$tj';
  }

  Future<void> _maybeRunBench() async {
    String? mode;
    try {
      mode = await _channel.invokeMethod<String>('getBenchMode');
    } catch (_) {
      return;
    }
    if (mode == null || mode.isEmpty) return;

    if (mode == 'ui') {
      const int totalFrames = 100;
      final List<double> frameMs = List<double>.filled(totalFrames, 0.0);
      int idx = 0;

      void stepFrame(Duration _) {
        final int k = idx;
        final Stopwatch sw = Stopwatch()..start();
        setState(() {
          _runUiStep();
        });
        // Capture full Dart build + layout + paint duration via postFrameCallback on same frame
        SchedulerBinding.instance.addPostFrameCallback((__) {
          sw.stop();
          frameMs[k] = sw.elapsedMicroseconds / 1000.0;
          idx++;
          if (idx < totalFrames) {
            SchedulerBinding.instance.scheduleFrameCallback(stepFrame);
          } else {
            frameMs.sort();
            double sum = 0.0;
            for (final double v in frameMs) sum += v;
            final double avg = sum / totalFrames;
            final double med = (frameMs[49] + frameMs[50]) / 2.0;
            final double p95 = frameMs[94];
            debugPrint(
              'FlutterBench: BENCH_UI|frames=$totalFrames|build_median_ms=${med.toStringAsFixed(3)}|build_p95_ms=${p95.toStringAsFixed(3)}|build_avg_ms=${avg.toStringAsFixed(3)}|checksum=$_checksum|memLive=0',
            );
          }
        });
      }

      SchedulerBinding.instance.scheduleFrameCallback(stepFrame);
    } else if (mode == 'compute') {
      String last = _runComputeOnce();
      const int runs = 5;
      final List<double> nb = List<double>.filled(runs, 0.0);
      final List<double> bt = List<double>.filled(runs, 0.0);
      final List<double> js = List<double>.filled(runs, 0.0);
      final List<double> tot = List<double>.filled(runs, 0.0);
      for (int r = 0; r < runs; r++) {
        last = _runComputeOnce();
        for (final String part in last.split('|')) {
          if (part.startsWith('nbody_ms=')) nb[r] = double.parse(part.substring(9));
          else if (part.startsWith('trees_ms=')) bt[r] = double.parse(part.substring(9));
          else if (part.startsWith('json_ms=')) js[r] = double.parse(part.substring(8));
          else if (part.startsWith('total_ms=')) tot[r] = double.parse(part.substring(9));
        }
      }
      nb.sort(); bt.sort(); js.sort(); tot.sort();
      setState(() {
        _lastComputeSummary = last;
      });
      debugPrint(
        'FlutterBench: BENCH_COMPUTE_MEDIAN|nbody_ms=${nb[2].toStringAsFixed(2)}|trees_ms=${bt[2].toStringAsFixed(2)}|json_ms=${js[2].toStringAsFixed(2)}|total_ms=${tot[2].toStringAsFixed(2)}|memLive=0|raw=$last',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final int total = _items.length;
    int doneCnt = 0;
    for (int i = 0; i < total; i++) {
      if (_items[i].done) doneCnt++;
    }
    final int activeCnt = total - doneCnt;
    final double pct = total > 0 ? doneCnt / total : 0.0;

    final List<TodoItem> visible = <TodoItem>[];
    for (int i = 0; i < total; i++) {
      final TodoItem it = _items[i];
      final bool show = _filter == 'all' ? true : (_filter == 'active' ? !it.done : it.done);
      if (show) visible.add(it);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Bench TODO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F7F7),
                border: Border.all(color: const Color(0xFFE2E2E2)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Total: $total | Active: $activeCnt | Done: $doneCnt',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: pct, minHeight: 6),
                  if (_lastComputeSummary.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(_lastComputeSummary, style: const TextStyle(fontSize: 12, color: Color(0xFF525252))),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                for (final (String lbl, String key) in <(String, String)>[
                  ('All', 'all'),
                  ('Active', 'active'),
                  ('Done', 'done'),
                ]) ...<Widget>[
                  ChoiceChip(
                    label: Text(lbl),
                    selected: _filter == key,
                    onSelected: (_) => setState(() => _filter = key),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: <Widget>[
                    for (final TodoItem item in visible)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                        child: Row(
                          children: <Widget>[
                            Checkbox(
                              value: item.done,
                              onChanged: (_) => setState(() => item.done = !item.done),
                            ),
                            Expanded(child: Text(item.title)),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEEEEE),
                                border: Border.all(color: const Color(0xFFE2E2E2)),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                item.priority == 0 ? 'Low' : (item.priority == 1 ? 'Med' : 'High'),
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
