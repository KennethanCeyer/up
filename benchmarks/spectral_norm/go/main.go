
package main
import ("fmt"; "math")
func evalA(i, j int) float64 { ij := i + j; return 1.0 / float64(ij*(ij+1)/2+i+1) }
func evalAu(u, au []float64) {
    for i := range au { s := 0.0; for j, uj := range u { s += evalA(i, j) * uj }; au[i] = s }
}
func evalAtu(u, au []float64) {
    for i := range au { s := 0.0; for j, uj := range u { s += evalA(j, i) * uj }; au[i] = s }
}
func main() {
    n := 2000
    u := make([]float64, n); v := make([]float64, n); t := make([]float64, n)
    for i := range u { u[i] = 1.0 }
    for i := 0; i < 10; i++ { evalAu(u, t); evalAtu(t, v); evalAu(v, t); evalAtu(t, u) }
    vBv, vv := 0.0, 0.0
    for i := 0; i < n; i++ { vBv += u[i]*v[i]; vv += v[i]*v[i] }
    fmt.Printf("%.9f\n", math.Sqrt(vBv/vv))
}
