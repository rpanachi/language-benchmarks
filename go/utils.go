package main

import (
	"encoding/json"
	"io/ioutil"
	"os"
	"time"
)

type Person struct {
	Name string `json:"name"`
	Age  int    `json:"age"`
}

type JsonDataResult struct {
	Data     []Person
	JsonTime float64
}

// LoadJsonData loads and parses JSON data file.
// Returns JsonDataResult with data and jsonTime (parsing time in seconds).
func LoadJsonData() JsonDataResult {
	// Get data file from environment or use default
	dataFile := os.Getenv("DATA_FILE")
	if dataFile == "" {
		dataFile = "../data/people_100k.json"
	}

	// Measure JSON parsing time
	jsonStart := time.Now()
	fileContent, err := ioutil.ReadFile(dataFile)
	if err != nil {
		panic(err)
	}

	var data []Person
	err = json.Unmarshal(fileContent, &data)
	if err != nil {
		panic(err)
	}
	jsonTime := time.Since(jsonStart).Seconds()

	return JsonDataResult{Data: data, JsonTime: jsonTime}
}

