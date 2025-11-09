#!/bin/bash

# Language Benchmarks - Run All Experiments and Display Results Table
# Usage: ./run.sh [100k|1m|10m|100m]
# Default: 100k

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Parse dataset size argument
DATASET_SIZE="${1:-100k}"
if [ "$DATASET_SIZE" != "100k" ] && [ "$DATASET_SIZE" != "1m" ] && [ "$DATASET_SIZE" != "10m" ] && [ "$DATASET_SIZE" != "100m" ]; then
    echo "Error: Invalid dataset size. Use '100k', '1m', '10m', or '100m'"
    echo "Usage: $0 [100k|1m|10m|100m]"
    exit 1
fi

DATA_FILE_RELATIVE="../data/people_${DATASET_SIZE}.json"
DATA_FILE_ABSOLUTE="$SCRIPT_DIR/data/people_${DATASET_SIZE}.json"

# Function to generate JSON data file
generate_json_data() {
    local size=$1
    local output_file=$2
    
    # Determine number of records
    local num_records
    if [ "$size" = "100k" ]; then
        num_records=100000
    elif [ "$size" = "1m" ]; then
        num_records=1000000
    elif [ "$size" = "10m" ]; then
        num_records=10000000
    elif [ "$size" = "100m" ]; then
        num_records=100000000
    else
        echo "Error: Invalid dataset size for generation: $size"
        return 1
    fi
    
    # Check if Python is available
    if ! command -v python3 &> /dev/null; then
        echo "Error: Python3 is required to generate JSON data files"
        return 1
    fi
    
    # Generate JSON file using Python
    # For large datasets (100m+), use incremental writing to avoid memory issues
    python3 << EOF
import json
import random
import os

num_records = $num_records
output_file = "$output_file"

# Create data directory if it doesn't exist
os.makedirs(os.path.dirname(output_file), exist_ok=True)

random.seed(42)  # For reproducible results

# For very large datasets, write incrementally to avoid memory issues
if num_records >= 100000000:
    print(f"Generating {num_records:,} records (this may take a while)...")
    with open(output_file, 'w') as f:
        f.write('[')
        for i in range(num_records):
            if i > 0:
                f.write(',')
            person = {
                "name": f"Person_{i}",
                "age": random.randint(1, 100)
            }
            f.write(json.dumps(person, separators=(',', ':')))
            if (i + 1) % 1000000 == 0:
                print(f"  Progress: {i + 1:,} / {num_records:,} records ({100 * (i + 1) / num_records:.1f}%)")
        f.write(']')
else:
    # For smaller datasets, use standard approach
    data = []
    for i in range(num_records):
        data.append({
            "name": f"Person_{i}",
            "age": random.randint(1, 100)
        })
    
    with open(output_file, 'w') as f:
        json.dump(data, f, separators=(',', ':'))

print(f"Generated {num_records:,} records in {output_file}")
EOF
}

echo "========================================="
echo "Language Benchmarks - Dataset: $DATASET_SIZE"
echo "========================================="
echo ""

# Generate JSON data file if it doesn't exist
if [ ! -f "$DATA_FILE_ABSOLUTE" ]; then
    echo "Generating JSON data file..."
    generate_json_data "$DATASET_SIZE" "$DATA_FILE_ABSOLUTE"
    if [ $? -ne 0 ]; then
        echo "Error: Failed to generate data file"
        exit 1
    fi
    echo ""
fi

echo "Using dataset: $DATASET_SIZE ($DATA_FILE_ABSOLUTE)"
echo ""

# Temporary file to store results
RESULTS_FILE=$(mktemp)
VERSIONS_FILE=$(mktemp)
trap "rm -f $RESULTS_FILE $VERSIONS_FILE" EXIT

# Function to get version
get_version() {
    local lang=$1
    local provided_version=$2
    local version="N/A"
    
    # If version is provided as second argument, use it
    if [ -n "$provided_version" ]; then
        version="$provided_version"
        echo "$lang|$version" >> "$VERSIONS_FILE"
        return
    fi
    
    case "$lang" in
        "Python")
            version=$(python3 --version 2>/dev/null | awk '{print $2}' || echo "N/A")
            ;;
        "JavaScript")
            version=$(node --version 2>/dev/null | sed 's/v//' || echo "N/A")
            ;;
        "Java")
            version=$(java -version 2>&1 | head -n 1 | awk -F '"' '{print $2}' || echo "N/A")
            ;;
        "Go")
            version=$(go version 2>/dev/null | awk '{print $3}' | sed 's/go//' || echo "N/A")
            ;;
        "PHP")
            version=$(php --version 2>/dev/null | head -n 1 | awk '{print $2}' || echo "N/A")
            ;;
        "Ruby")
            version=$(ruby --version 2>/dev/null | awk '{print $2}' || echo "N/A")
            ;;
        "Ruby (rbenv)")
            # This will be set when running rbenv version
            version="$2"
            ;;
        "C")
            # Handle both gcc and clang (which gcc often aliases to on macOS)
            version=$(gcc --version 2>/dev/null | head -n 1 | sed 's/.*version \([0-9.]*\).*/\1/' | awk '{print $1}' || echo "N/A")
            ;;
    esac
    
    echo "$lang|$version" >> "$VERSIONS_FILE"
}

echo "Phase 1: Compiling languages..."
echo ""

# Compilation phase
compile_success=true

# Compile C
if command -v gcc &> /dev/null; then
    echo -n "Compiling C... "
    cd "$SCRIPT_DIR/c"
    if make > /dev/null 2>&1; then
        echo "✓"
    else
        echo "✗"
        compile_success=false
    fi
    cd "$SCRIPT_DIR"
fi

# Compile Java
if command -v javac &> /dev/null && command -v java &> /dev/null; then
    echo -n "Compiling Java... "
    if [ ! -f "$SCRIPT_DIR/java/gson.jar" ]; then
        cd "$SCRIPT_DIR/java"
        curl -L -o gson.jar https://repo1.maven.org/maven2/com/google/code/gson/gson/2.10.1/gson-2.10.1.jar 2>/dev/null || \
        wget -O gson.jar https://repo1.maven.org/maven2/com/google/code/gson/gson/2.10.1/gson-2.10.1.jar 2>/dev/null || true
        cd "$SCRIPT_DIR"
    fi
    
    if [ -f "$SCRIPT_DIR/java/gson.jar" ]; then
        cd "$SCRIPT_DIR/java"
        if javac -cp gson.jar Utils.java ForLoop.java ForEach.java MapReduce.java 2>/dev/null; then
            echo "✓"
        else
            echo "✗"
            compile_success=false
        fi
        cd "$SCRIPT_DIR"
    else
        echo "✗ (Gson not found)"
        compile_success=false
    fi
fi

# Compile Go
if command -v go &> /dev/null; then
    echo -n "Compiling Go... "
    cd "$SCRIPT_DIR/go"
    if go build -o for_loop for_loop.go utils.go 2>/dev/null && \
       go build -o foreach foreach.go utils.go 2>/dev/null && \
       go build -o map_reduce map_reduce.go utils.go 2>/dev/null; then
        echo "✓"
    else
        echo "✗"
        compile_success=false
    fi
    cd "$SCRIPT_DIR"
fi

echo ""
echo "Phase 2: Running benchmarks..."
echo ""

# Function to run experiment and capture time
run_experiment() {
    local lang=$1
    local strategy=$2
    local cmd=$3
    
    # Export DATA_FILE so language scripts can use it (relative path from subdirectories)
    export DATA_FILE="$DATA_FILE_RELATIVE"
    
    local output=$(cd "$SCRIPT_DIR" && eval "$cmd" 2>/dev/null)
    local time=$(echo "$output" | grep "^Time:" | awk '{print $2}')
    local json_time=$(echo "$output" | grep "^JSON Time:" | awk '{print $3}')
    
    if [ -n "$time" ]; then
        echo "$lang|$strategy|$time|$json_time" >> "$RESULTS_FILE"
        return 0
    else
        echo "$lang|$strategy|N/A|N/A" >> "$RESULTS_FILE"
        return 1
    fi
}

# Run Python experiments (interpreted)
if command -v python3 &> /dev/null; then
    echo "Benchmarking Python..."
    get_version "Python"
    run_experiment "Python" "For Loop" "cd $SCRIPT_DIR/python && python3 for_loop.py"
    run_experiment "Python" "ForEach" "cd $SCRIPT_DIR/python && python3 foreach.py"
    run_experiment "Python" "Map/Reduce" "cd $SCRIPT_DIR/python && python3 map_reduce.py"
fi

# Run JavaScript experiments (interpreted)
if command -v node &> /dev/null; then
    echo "Benchmarking JavaScript..."
    get_version "JavaScript"
    run_experiment "JavaScript" "For Loop" "cd $SCRIPT_DIR/javascript && node for_loop.js"
    run_experiment "JavaScript" "ForEach" "cd $SCRIPT_DIR/javascript && node foreach.js"
    run_experiment "JavaScript" "Map/Reduce" "cd $SCRIPT_DIR/javascript && node map_reduce.js"
fi

# Run Java experiments (compiled)
if command -v java &> /dev/null && [ -f "$SCRIPT_DIR/java/gson.jar" ] && \
   [ -f "$SCRIPT_DIR/java/ForLoop.class" ] && [ -f "$SCRIPT_DIR/java/ForEach.class" ] && \
   [ -f "$SCRIPT_DIR/java/MapReduce.class" ]; then
    echo "Benchmarking Java..."
    get_version "Java"
    run_experiment "Java" "For Loop" "cd $SCRIPT_DIR/java && java -cp .:gson.jar ForLoop 2>/dev/null"
    run_experiment "Java" "ForEach" "cd $SCRIPT_DIR/java && java -cp .:gson.jar ForEach 2>/dev/null"
    run_experiment "Java" "Map/Reduce" "cd $SCRIPT_DIR/java && java -cp .:gson.jar MapReduce 2>/dev/null"
fi

# Run Go experiments (compiled)
if command -v go &> /dev/null && [ -f "$SCRIPT_DIR/go/for_loop" ] && \
   [ -f "$SCRIPT_DIR/go/foreach" ] && [ -f "$SCRIPT_DIR/go/map_reduce" ]; then
    echo "Benchmarking Go..."
    get_version "Go"
    run_experiment "Go" "For Loop" "cd $SCRIPT_DIR/go && ./for_loop"
    run_experiment "Go" "ForEach" "cd $SCRIPT_DIR/go && ./foreach"
    run_experiment "Go" "Map/Reduce" "cd $SCRIPT_DIR/go && ./map_reduce"
fi

# Run PHP experiments (interpreted)
if command -v php &> /dev/null; then
    echo "Benchmarking PHP..."
    get_version "PHP"
    run_experiment "PHP" "For Loop" "cd $SCRIPT_DIR/php && php for_loop.php 2>/dev/null"
    run_experiment "PHP" "ForEach" "cd $SCRIPT_DIR/php && php foreach.php 2>/dev/null"
    run_experiment "PHP" "Map/Reduce" "cd $SCRIPT_DIR/php && php map_reduce.php 2>/dev/null"
fi

# Run Ruby experiments (interpreted)
if command -v ruby &> /dev/null; then
    # Test system Ruby
    echo "Benchmarking Ruby (system)..."
    get_version "Ruby"
    run_experiment "Ruby" "For Loop" "cd $SCRIPT_DIR/ruby && ruby for_loop.rb"
    run_experiment "Ruby" "ForEach" "cd $SCRIPT_DIR/ruby && ruby foreach.rb"
    run_experiment "Ruby" "Map/Reduce" "cd $SCRIPT_DIR/ruby && ruby map_reduce.rb"
    
    # Test rbenv Ruby if available and has multiple versions
    if command -v rbenv &> /dev/null; then
        rbenv_versions=$(rbenv versions --bare 2>/dev/null)
        if [ -n "$rbenv_versions" ]; then
            # Get the latest version (last in sorted list)
            latest_rbenv_version=$(echo "$rbenv_versions" | sort -V | tail -1)
            system_ruby_version=$(ruby --version 2>/dev/null | awk '{print $2}' | sed 's/p[0-9]*//')
            
            # Filter out "system" and get actual version numbers
            rbenv_actual_versions=$(echo "$rbenv_versions" | grep -v "^system$" | grep -v "^$")
            
            # Test rbenv version if it exists and is different from system
            if [ -n "$rbenv_actual_versions" ]; then
                # Get the latest version (last in sorted list)
                latest_rbenv_version=$(echo "$rbenv_actual_versions" | sort -V | tail -1)
                
                if [ -n "$latest_rbenv_version" ]; then
                    echo "Benchmarking Ruby (rbenv $latest_rbenv_version)..."
                    get_version "Ruby" "$latest_rbenv_version"
                    
                    # Initialize rbenv if needed (for non-interactive shells)
                    if [ -n "$RBENV_ROOT" ]; then
                        eval "$(rbenv init - bash 2>/dev/null || rbenv init - 2>/dev/null)" 2>/dev/null
                    elif [ -d "$HOME/.rbenv" ]; then
                        export PATH="$HOME/.rbenv/bin:$PATH"
                        eval "$(rbenv init - bash 2>/dev/null || rbenv init - 2>/dev/null)" 2>/dev/null
                    fi
                    
                    # Use rbenv to run with specific version
                    run_experiment "Ruby" "For Loop" "cd $SCRIPT_DIR/ruby && rbenv shell $latest_rbenv_version 2>/dev/null; rbenv exec ruby for_loop.rb"
                    run_experiment "Ruby" "ForEach" "cd $SCRIPT_DIR/ruby && rbenv shell $latest_rbenv_version 2>/dev/null; rbenv exec ruby foreach.rb"
                    run_experiment "Ruby" "Map/Reduce" "cd $SCRIPT_DIR/ruby && rbenv shell $latest_rbenv_version 2>/dev/null; rbenv exec ruby map_reduce.rb"
                fi
            fi
        fi
    fi
fi

# Run C experiments (compiled)
if command -v gcc &> /dev/null && [ -f "$SCRIPT_DIR/c/for_loop" ] && \
   [ -f "$SCRIPT_DIR/c/foreach" ] && [ -f "$SCRIPT_DIR/c/map_reduce" ]; then
    echo "Benchmarking C..."
    get_version "C"
    run_experiment "C" "For Loop" "cd $SCRIPT_DIR/c && ./for_loop"
    run_experiment "C" "ForEach" "cd $SCRIPT_DIR/c && ./foreach"
    run_experiment "C" "Map/Reduce" "cd $SCRIPT_DIR/c && ./map_reduce"
fi

# Get unique languages
languages=$(cut -d'|' -f1 "$RESULTS_FILE" | sort -u)

# Display results table
echo ""
echo "========================================="
echo "Benchmark Results (Time in seconds)"
echo "========================================="
echo ""

# Calculate column widths
max_lang_len=10
max_version_len=15
for lang in $languages; do
    if [ ${#lang} -gt $max_lang_len ]; then
        max_lang_len=${#lang}
    fi
    version=$(grep "^${lang}|" "$VERSIONS_FILE" | cut -d'|' -f2)
    if [ ${#version} -gt $max_version_len ]; then
        max_version_len=${#version}
    fi
done

# JSON times will be extracted per language in the loop below

# Print header
echo "Dataset: $DATASET_SIZE"
printf "%-${max_lang_len}s | %-${max_version_len}s | %-12s | %-12s | %-12s | %-12s\n" "Language" "Version" "JSON Time" "For Loop" "ForEach" "Map/Reduce"
printf "%-${max_lang_len}s-+-%-${max_version_len}s-+-%-12s-+-%-12s-+-%-12s-+-%-12s\n" \
    "$(printf '%*s' $max_lang_len '' | tr ' ' '-')" \
    "$(printf '%*s' $max_version_len '' | tr ' ' '-')" \
    "$(printf '%*s' 12 '' | tr ' ' '-')" \
    "$(printf '%*s' 12 '' | tr ' ' '-')" \
    "$(printf '%*s' 12 '' | tr ' ' '-')" \
    "$(printf '%*s' 12 '' | tr ' ' '-')"

# Print rows - handle multiple versions of the same language
for lang in $languages; do
    # Get all versions for this language
    versions=$(grep "^${lang}|" "$VERSIONS_FILE" | cut -d'|' -f2)
    
    # If no versions found, use N/A
    if [ -z "$versions" ]; then
        versions="N/A"
    fi
    
    # For each version, print a row
    for version in $versions; do
        version=${version:-N/A}
        
        # Find results for this language and version combination
        # We need to match results that belong to this version
        # Since results don't store version, we'll use the order: first set of results = first version, etc.
        
        # Get all results for this language
        lang_results=$(grep "^${lang}|" "$RESULTS_FILE")
        
        # Count how many versions we've seen so far for this language
        version_index=0
        for v in $(grep "^${lang}|" "$VERSIONS_FILE" | cut -d'|' -f2); do
            if [ "$v" = "$version" ]; then
                break
            fi
            version_index=$((version_index + 1))
        done
        
        # Get results for this version (each version has 3 strategies)
        # We'll use a simple approach: assume results are in order
        if [ "$version_index" -eq 0 ]; then
            # First version - get first 3 results
            loop_time=$(echo "$lang_results" | grep "For Loop" | head -1 | cut -d'|' -f3)
            foreach_time=$(echo "$lang_results" | grep "ForEach" | head -1 | cut -d'|' -f3)
            mapreduce_time=$(echo "$lang_results" | grep "Map/Reduce" | head -1 | cut -d'|' -f3)
            json_time=$(echo "$lang_results" | head -1 | cut -d'|' -f4)
        else
            # Subsequent versions - get results starting from index 3*version_index
            loop_time=$(echo "$lang_results" | grep "For Loop" | sed -n "$((version_index + 1))p" | cut -d'|' -f3)
            foreach_time=$(echo "$lang_results" | grep "ForEach" | sed -n "$((version_index + 1))p" | cut -d'|' -f3)
            mapreduce_time=$(echo "$lang_results" | grep "Map/Reduce" | sed -n "$((version_index + 1))p" | cut -d'|' -f3)
            json_time=$(echo "$lang_results" | sed -n "$((version_index * 3 + 1))p" | cut -d'|' -f4)
        fi
        
        # Default to N/A if not found
        json_time=${json_time:-N/A}
        loop_time=${loop_time:-N/A}
        foreach_time=${foreach_time:-N/A}
        mapreduce_time=${mapreduce_time:-N/A}
        
        printf "%-${max_lang_len}s | %-${max_version_len}s | %-12s | %-12s | %-12s | %-12s\n" "$lang" "$version" "$json_time" "$loop_time" "$foreach_time" "$mapreduce_time"
    done
done

echo ""

