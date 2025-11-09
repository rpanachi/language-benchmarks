#!/usr/bin/env python3
import json
import time
import os

def load_json_data():
    """
    Load and parse JSON data file.
    Returns tuple: (data, json_time) where json_time is the parsing time in seconds.
    """
    # Get data file from environment or use default
    data_file = os.environ.get('DATA_FILE', '../data/people_100k.json')
    
    # Measure JSON parsing time
    json_start = time.time()
    with open(data_file, 'r') as f:
        data = json.load(f)
    json_time = time.time() - json_start
    
    return data, json_time

