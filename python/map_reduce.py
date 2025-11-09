#!/usr/bin/env python3
import time
import sys
import os

# Add parent directory to path to import utils
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from utils import load_json_data

# Load JSON data
data, json_time = load_json_data()

# Start timing (after reading JSON)
start_time = time.time()

# Count adults using map/reduce approach
count = sum(1 for person in data if person['age'] >= 18)

# End timing
elapsed_time = time.time() - start_time

print(f"Adults: {count}")
print(f"Time: {elapsed_time:.6f} seconds")
print(f"JSON Time: {json_time:.6f} seconds")

