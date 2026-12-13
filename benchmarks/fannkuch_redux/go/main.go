
package main
import "fmt"
func fannkuch(n int) {
    perm := make([]int, n); perm1 := make([]int, n); count := make([]int, n)
    for i := 0; i < n; i++ { perm1[i] = i }
    maxFlips, checksum, permCount, r := 0, 0, 0, n
    for {
        for r != 1 { count[r-1] = r; r-- }
        copy(perm, perm1)
        flips, k := 0, perm[0]
        for k != 0 {
            k2 := (k + 1) >> 1
            for i := 0; i < k2; i++ { perm[i], perm[k-i] = perm[k-i], perm[i] }
            flips++; k = perm[0]
        }
        if flips > maxFlips { maxFlips = flips }
        if permCount&1 == 0 { checksum += flips } else { checksum -= flips }
        permCount++
        for {
            if r == n { fmt.Printf("%d\nPfannkuchen(%d) = %d\n", checksum, n, maxFlips); return }
            p0 := perm1[0]
            for i := 0; i < r; i++ { perm1[i] = perm1[i+1] }
            perm1[r] = p0
            count[r]--
            if count[r] > 0 { break }
            r++
        }
    }
}
func main() { fannkuch(10) }
