
using System;
class Node {
    public Node? l, r;
    public Node(Node? l, Node? r) { this.l = l; this.r = r; }
    public static Node Make(int d) => d == 0 ? new Node(null, null) : new Node(Make(d-1), Make(d-1));
    public int Check() => l == null ? 1 : 1 + l.Check() + r!.Check();
}
class Program {
    static void Main() {
        int minD = 4, maxD = 16, stD = maxD + 1;
        Console.WriteLine($"stretch tree of depth {stD}\t check: {Node.Make(stD).Check()}");
        var ll = Node.Make(maxD);
        for (int d = minD; d <= maxD; d += 2) {
            int iters = 1 << (maxD - d + minD), chk = 0;
            for (int i = 0; i < iters; i++) chk += Node.Make(d).Check();
            Console.WriteLine($"{iters}\t trees of depth {d}\t check: {chk}");
        }
        Console.WriteLine($"long lived tree of depth {maxD}\t check: {ll.Check()}");
    }
}
