package main

import (
	"fmt"
	"time"
)

func main() {
	// Load JSON data
	result := LoadJsonData()
	data := result.Data
	jsonTime := result.JsonTime

	// Start timing (after reading JSON)
	startTime := time.Now()

	// Count adults using map/reduce approach (filter + count)
	count := 0
	for _, person := range data {
		if person.Age >= 18 {
			count++
		}
	}
	// Note: Go doesn't have built-in map/reduce, but we can use a functional approach
	// For a more functional style, we could use a library, but for benchmarking
	// we'll use a simple filter-like approach

	// End timing
	elapsedTime := time.Since(startTime).Seconds()

	fmt.Printf("Adults: %d\n", count)
	fmt.Printf("Time: %.6f seconds\n", elapsedTime)
	fmt.Printf("JSON Time: %.6f seconds\n", jsonTime)
}

