package main

import "fmt"

func main() {
	var best, at uint64
	for n := uint64(1); n < 1_000_000; n++ {
		x, steps := n, uint64(1)
		for x != 1 {
			if x%2 == 0 {
				x = x / 2
			} else {
				x = 3*x + 1
			}
			steps++
		}
		if steps > best {
			best, at = steps, n
		}
	}
	fmt.Println(at, best)
}
