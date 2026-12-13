
package main
import ("fmt"; "sync")
func chunk(y0, y1, size int) int64 {
    inv := 2.0 / float64(size)
    var chk int64
    for y := y0; y < y1; y++ {
        ci := float64(y)*inv - 1.0
        var byteAcc int64; bitNum := 0
        for x := 0; x < size; x++ {
            cr := float64(x)*inv - 1.5
            zr, zi, tr, ti := 0.0, 0.0, 0.0, 0.0
            for i := 0; i < 50 && tr+ti <= 4.0; i++ {
                zi = 2.0*zr*zi + ci
                zr = tr - ti + cr
                tr = zr * zr; ti = zi * zi
            }
            byteAcc <<= 1
            if tr+ti <= 4.0 { byteAcc |= 1 }
            bitNum++
            if bitNum == 8 { chk = (chk*31 + byteAcc) & 2147483647; byteAcc = 0; bitNum = 0 }
        }
        if bitNum > 0 { byteAcc <<= (8 - bitNum); chk = (chk*31 + byteAcc) & 2147483647 }
    }
    return chk
}
func main() {
    sz := 4000; q := sz / 4
    var r [4]int64
    var wg sync.WaitGroup
    wg.Add(4)
    for i := 0; i < 4; i++ {
        go func(idx int) { defer wg.Done(); r[idx] = chunk(idx*q, (idx+1)*q, sz) }(i)
    }
    wg.Wait()
    fmt.Println(r[0] ^ r[1] ^ r[2] ^ r[3])
}
