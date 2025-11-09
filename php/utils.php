<?php
/**
 * Load and parse JSON data file.
 * Returns array with 'data' and 'jsonTime' (parsing time in seconds).
 */
function loadJsonData() {
    // Increase memory limit for large datasets (1M records need more memory)
    ini_set('memory_limit', '2G');
    
    // Get data file from environment or use default
    $dataFile = getenv('DATA_FILE') ?: '../data/people_100k.json';
    
    // Measure JSON parsing time
    $jsonStart = microtime(true);
    $jsonContent = file_get_contents($dataFile);
    if ($jsonContent === false) {
        fprintf(STDERR, "Error: Could not read file: %s\n", $dataFile);
        exit(1);
    }
    $data = json_decode($jsonContent, true);
    if ($data === null && json_last_error() !== JSON_ERROR_NONE) {
        fprintf(STDERR, "Error: JSON decode failed: %s\n", json_last_error_msg());
        exit(1);
    }
    $jsonTime = microtime(true) - $jsonStart;
    
    return ['data' => $data, 'jsonTime' => $jsonTime];
}
?>

