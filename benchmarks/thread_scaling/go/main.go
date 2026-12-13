package main
import ("fmt"; "os"; "strconv"; "sync")
func taskWork(id int64) int64 {
    var acc int64
    for j := int64(0); j < 200; j++ {
        acc += ((id*31 + j) ^ (j * 7)) & 1023
    }
    return acc
}
func main() {
    n, _ := strconv.Atoi(os.Args[1])
    res := make([]int64, n)
    var wg sync.WaitGroup
    wg.Add(n)
    for i := 0; i < n; i++ {
        go func(idx int) {
            res[idx] = taskWork(int64(idx))
            wg.Done()
        }(i)
    }
    wg.Wait()
    var tot int64
    for _, v := range res { tot += v }
    fmt.Println(tot)
}
