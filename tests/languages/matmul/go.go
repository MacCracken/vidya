package main

import "fmt"

func main() {
	const n = 400
	a := make([]float64, n*n)
	b := make([]float64, n*n)
	c := make([]float64, n*n)
	for i := range n * n {
		a[i] = float64(i % 7)
		b[i] = float64(i % 5)
	}
	for i := range n {
		for k := range n {
			x := a[i*n+k]
			for j := range n {
				c[i*n+j] += x * b[k*n+j]
			}
		}
	}
	sum := 0.0
	for _, v := range c {
		sum += v
	}
	fmt.Println(int64(sum))
}
