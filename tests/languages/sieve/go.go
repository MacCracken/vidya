package main

import "fmt"

func main() {
	const n = 20_000_000
	s := make([]byte, n+1)
	for i := range s {
		s[i] = 1
	}
	for i := 2; i*i <= n; i++ {
		if s[i] != 0 {
			for j := i * i; j <= n; j += i {
				s[j] = 0
			}
		}
	}
	count := 0
	for i := 2; i <= n; i++ {
		if s[i] != 0 {
			count++
		}
	}
	fmt.Println(count)
}
