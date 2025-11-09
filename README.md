# Language Performance Benchmarks: Iteration Strategies Comparison

## Executive Summary

This benchmark suite compares the performance of different iteration strategies across seven programming languages (C, Java, JavaScript, Python, Go, PHP, Ruby) when processing large JSON datasets. The experiment measures how efficiently each language counts adults (age ≥ 18) using three distinct approaches: indexed for loops, iterator-based loops, and functional map/reduce patterns.

## Experiment Overview

### Objective
Evaluate and compare the performance characteristics of different iteration strategies across multiple programming languages when processing large-scale JSON data.

### Test Scenario
Count the number of adults (age ≥ 18) from a JSON array containing person records with the structure:
```json
{"name": "Person_0", "age": 82}
```

### Dataset Sizes
The benchmarks support multiple dataset sizes to analyze performance scaling:
- **100k**: 100,000 records (~3 MB)
- **1m**: 1,000,000 records (~30 MB)
- **10m**: 10,000,000 records (~300 MB)
- **100m**: 100,000,000 records (~3 GB)

JSON data files are automatically generated on first run using a reproducible random seed.

## Iteration Strategies Tested

### 1. For Loop (Indexed Access)
Traditional indexed for loop accessing elements by position:
```python
for i in range(len(data)):
    if data[i]['age'] >= 18:
        count += 1
```

### 2. ForEach/Iterator
Language-native iterator or range-based loops:
```python
for person in data:
    if person['age'] >= 18:
        count += 1
```

### 3. Map/Reduce (Functional)
Functional programming approach using filter, map, or reduce:
```python
count = len([p for p in data if p['age'] >= 18])
# or
count = sum(1 for p in data if p['age'] >= 18)
```

## Languages Tested

| Language | Runtime | Compilation |
|----------|---------|-------------|
| **C** | GCC/Clang | Compiled (native binary) |
| **Java** | JVM | Compiled to bytecode |
| **JavaScript** | Node.js | Interpreted |
| **Python** | CPython | Interpreted |
| **Go** | Go runtime | Compiled (native binary) |
| **PHP** | PHP | Interpreted |
| **Ruby** | Ruby | Interpreted |

## Performance Metrics

### Timing Methodology
Each experiment measures two distinct time intervals:

1. **JSON Parsing Time**: Time to read and parse the JSON file into memory
2. **Processing Time**: Time to iterate through the data and count adults (excluding JSON parsing)

This separation allows for:
- Understanding the overhead of JSON parsing in each language
- Comparing pure iteration/processing performance
- Identifying bottlenecks in data loading vs. data processing

### Output Format
Each experiment outputs:
```
Adults: 82000
Time: 0.012345
JSON Time: 0.045678
```

## Running the Benchmarks

### Quick Start
```bash
# Run with default dataset (100k)
./run.sh

# Run with specific dataset size
./run.sh 100k
./run.sh 1m
./run.sh 10m
./run.sh 100m
```

### Execution Flow
1. **Data Generation**: Automatically generates JSON data file if it doesn't exist
2. **Compilation Phase**: Compiles all languages that require compilation (C, Java, Go)
3. **Benchmark Execution**: Runs all three strategies for each available language
4. **Results Display**: Presents results in a formatted table

### Results Table Format
```
=========================================
Benchmark Results (Time in seconds)
=========================================

Dataset: 100k
Language    | Version | JSON Time | For Loop | ForEach | Map/Reduce
-----------+---------+-----------+----------+----------+------------
Python      | 3.11.0  | 0.045     | 0.012    | 0.011    | 0.015
JavaScript  | 20.5.0  | 0.038     | 0.008    | 0.007    | 0.009
...
```

## Project Structure

```
language-benchmarks/
├── c/                        # C implementations
│   ├── for_loop.c
│   ├── foreach.c
│   └── map_reduce.c
├── java/                     # Java implementations
│   ├── ForLoop.java
│   ├── ForEach.java
│   └── MapReduce.java
├── javascript/               # JavaScript/Node.js implementations
│   ├── for_loop.js
│   ├── foreach.js
│   └── map_reduce.js
├── python/                   # Python implementations
│   ├── for_loop.py
│   ├── foreach.py
│   └── map_reduce.py
├── go/                       # Go implementations
│   ├── for_loop.go
│   ├── foreach.go
│   └── map_reduce.go
├── php/                      # PHP implementations
│   ├── for_loop.php
│   ├── foreach.php
│   └── map_reduce.php
├── ruby/                     # Ruby implementations
│   ├── for_loop.rb
│   ├── foreach.rb
│   └── map_reduce.rb
└── run.sh                    # Main benchmark orchestration script
```

## Code Architecture

### Modular Design
All implementations follow a consistent modular structure:
- **Utility Module**: Each language has a `utils` file containing:
  - JSON file reading and parsing logic
  - JSON parsing time measurement
  - Common data structures (Person type)
- **Experiment Files**: Each strategy is implemented in a separate file that:
  - Imports/uses the utility module
  - Implements the specific iteration strategy
  - Measures processing time (excluding JSON parsing)
  - Outputs results in standardized format

### Environment Configuration
The `DATA_FILE` environment variable is set by `run.sh` to specify which dataset to use:
```bash
export DATA_FILE="../data/people_100k.json"
```

## Technical Details

### Dependencies
- **Python 3**: Built-in `json` module
- **Node.js**: Built-in `fs` and `JSON` modules
- **Java**: Gson library (auto-downloaded from Maven Central)
- **Go**: Standard library `encoding/json`
- **PHP**: Built-in `json_decode`
- **Ruby**: Built-in `json` gem
- **C**: cJSON library (auto-downloaded and compiled via Makefile)

### Memory Considerations
- PHP implementations set `memory_limit` to 2GB for large datasets
- Large dataset generation (100m) uses incremental writing to avoid memory exhaustion
- All implementations handle memory-efficient JSON parsing

### Reproducibility
- JSON data generation uses a fixed random seed (42) for reproducible datasets
- All timing measurements use high-precision timers:
  - Python: `time.time()`
  - JavaScript: `process.hrtime.bigint()`
  - Java: `System.nanoTime()`
  - Go: `time.Now()`
  - PHP: `microtime(true)`
  - Ruby: `Time.now`
  - C: `gettimeofday()`

## Real Execution Results (1 Million Records)

### Test Environment

**Hardware:**
- **System**: MacBook Pro (Mac16,7)
- **CPU**: Apple M4 Pro
- **Cores**: 14 (10 performance, 4 efficiency)
- **Memory**: 48 GB
- **Architecture**: ARM64 (Apple Silicon)
- **OS**: macOS 15.6.1

**Dataset:** 1 million records (~30 MB JSON file)

### Benchmark Results

```
=========================================
Benchmark Results (Time in seconds)
=========================================

Dataset: 1m
Language   | Version          | JSON Time    | For Loop     | ForEach      | Map/Reduce  
-----------+------------------+--------------+--------------+--------------+-------------
C          | 17.0.0           | 0.204161     | 0.001201     | 0.000990     | 0.001262    
Go         | 1.25.4           | 0.267567     | 0.000710     | 0.000650     | 0.000702    
Java       | 25.0.1           | 0.210515     | 0.009325     | 0.010860     | 0.011393    
JavaScript | 24.7.0           | 0.128631     | 0.003589     | 0.007890     | 0.009494    
PHP        | 8.4.12           | 0.164090     | 0.055699     | 0.075016     | 0.116636    
Python     | 3.9.6            | 0.192099     | 0.089870     | 0.064187     | 0.036109    
Ruby       | 2.6.10p210       | 0.615654     | 0.050009     | 0.041817     | 0.039133    
Ruby       | 3.4.7            | 0.277583     | 0.036665     | 0.030285     | 0.027468    
```

### Analysis

**Fastest Processing Times:**
- **For Loop**: Go (0.0007s) > C (0.0012s) > JavaScript (0.0036s) > Java (0.0093s) > Ruby 3.4.7 (0.037s) > Ruby 2.6.10p210 (0.050s) > PHP (0.056s) > Python (0.090s)
- **ForEach**: Go (0.0007s) > C (0.0010s) > JavaScript (0.0079s) > Java (0.0109s) > Ruby 3.4.7 (0.030s) > Ruby 2.6.10p210 (0.042s) > Python (0.064s) > PHP (0.075s)
- **Map/Reduce**: Go (0.0007s) > C (0.0013s) > Python (0.036s) > Ruby 3.4.7 (0.027s) > Ruby 2.6.10p210 (0.039s) > JavaScript (0.0095s) > Java (0.0114s) > PHP (0.117s)

**JSON Parsing Performance:**
- **Fastest**: JavaScript (0.129s) > PHP (0.164s) > Python (0.192s) > C (0.204s) > Java (0.211s) > Go (0.268s) > Ruby 3.4.7 (0.278s) > Ruby 2.6.10p210 (0.616s)
- JavaScript shows the fastest JSON parsing time, likely due to V8's optimized JSON parser
- Ruby 3.4.7 shows significant improvement over 2.6.10p210 (0.278s vs 0.616s), a 2.2x speedup

**Key Observations:**
1. **C and Go dominate processing**: C and Go show exceptional processing performance (0.0007-0.0013s), with sub-millisecond execution times
2. **Go's overall excellence**: Go achieves the fastest times across all strategies (0.0007s), demonstrating superior optimization
3. **JavaScript's JSON parsing lead**: JavaScript achieves the fastest JSON parsing time (0.129s), outperforming all compiled languages
4. **Ruby version comparison**: Ruby 3.4.7 significantly outperforms 2.6.10p210:
   - JSON parsing: 2.2x faster (0.278s vs 0.616s)
   - For Loop: 1.4x faster (0.037s vs 0.050s)
   - ForEach: 1.4x faster (0.030s vs 0.042s)
   - Map/Reduce: 1.4x faster (0.027s vs 0.039s)
5. **PHP's performance profile**: PHP shows competitive JSON parsing (0.164s) but slower processing times (0.056-0.117s)
6. **Python's Map/Reduce advantage**: Python's Map/Reduce (0.036s) is 2.5x faster than its For Loop (0.090s), showing functional programming benefits
7. **Java's balanced performance**: Java shows consistent, middle-tier performance across all metrics (0.009-0.211s)

**Note:** All 7 languages completed successfully in this test run, with Ruby tested in both system (2.6.10p210) and rbenv (3.4.7) versions. Results may vary based on system configuration, runtime versions, and system load.

## Key Findings (Example Results)

*Note: Actual results will vary based on hardware, system load, and language runtime versions.*

### Observations
1. **Compiled vs Interpreted**: Compiled languages (C, Go, Java) typically show superior performance
2. **JSON Parsing Overhead**: Can be significant, especially for interpreted languages
3. **Strategy Performance**: ForEach/iterator patterns often outperform indexed loops in modern languages
4. **Functional Patterns**: Map/reduce approaches may have overhead but provide cleaner code

### Performance Scaling
The benchmark suite allows analysis of how performance scales with dataset size:
- Linear scaling indicates efficient algorithms
- Non-linear scaling may reveal memory or algorithmic bottlenecks
- JSON parsing time typically scales linearly with file size

## Usage Examples

### Run Full Benchmark Suite
```bash
# Default (100k dataset)
./run.sh

# Large dataset (1 million records)
./run.sh 1m

# Very large dataset (100 million records)
# Note: This will take significant time and disk space (~3GB)
./run.sh 100m
```

### Individual Language Testing
```bash
# Python
cd python && python3 for_loop.py

# JavaScript
cd javascript && node for_loop.js

# C (requires compilation first)
cd c && make && ./for_loop
```

## Notes

- **System Load**: Results are affected by system load, CPU frequency scaling, and background processes
- **First Run**: Initial runs may be slower due to JIT compilation, caching, and file system effects
- **Disk I/O**: JSON parsing time includes file I/O, which varies with storage type (SSD vs HDD)
- **Memory**: Large datasets (100m) require significant RAM (several GB)
- **Platform Differences**: Results may vary between operating systems and architectures

## Contributing

This benchmark suite is designed to be:
- **Reproducible**: Fixed random seed ensures consistent data
- **Extensible**: Easy to add new languages or strategies
- **Modular**: Common utilities reduce code duplication
- **Automated**: Single script handles compilation, execution, and results display