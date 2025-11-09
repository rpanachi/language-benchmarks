require 'json'

# Load and parse JSON data file.
# Returns array: [data, json_time] where json_time is the parsing time in seconds.
def load_json_data
  # Get data file from environment or use default
  data_file = ENV['DATA_FILE'] || '../data/people_100k.json'
  
  # Measure JSON parsing time
  json_start = Time.now
  data = JSON.parse(File.read(data_file))
  json_time = Time.now - json_start
  
  [data, json_time]
end

