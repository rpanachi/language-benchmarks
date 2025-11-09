#!/usr/bin/env ruby
require_relative 'utils'

# Load JSON data
data, json_time = load_json_data

# Start timing (after reading JSON)
start_time = Time.now

# Count adults using map/reduce approach
count = data.select { |person| person['age'] >= 18 }.length

# End timing
elapsed_time = Time.now - start_time

puts "Adults: #{count}"
printf "Time: %.6f seconds\n", elapsed_time
printf "JSON Time: %.6f seconds\n", json_time

