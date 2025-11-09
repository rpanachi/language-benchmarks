#!/usr/bin/env ruby
require_relative 'utils'

# Load JSON data
data, json_time = load_json_data

# Start timing (after reading JSON)
start_time = Time.now

# Count adults using for loop with index
count = 0
for i in 0...data.length
  if data[i]['age'] >= 18
    count += 1
  end
end

# End timing
elapsed_time = Time.now - start_time

puts "Adults: #{count}"
printf "Time: %.6f seconds\n", elapsed_time
printf "JSON Time: %.6f seconds\n", json_time

