<?php
require_once __DIR__ . '/utils.php';

// Load JSON data
$result = loadJsonData();
$data = $result['data'];
$jsonTime = $result['jsonTime'];

// Start timing (after reading JSON)
$startTime = microtime(true);

// Count adults using map/reduce approach (array_filter)
$adults = array_filter($data, function($person) {
    return $person['age'] >= 18;
});
$count = count($adults);

// End timing
$elapsedTime = microtime(true) - $startTime;

echo "Adults: $count\n";
printf("Time: %.6f seconds\n", $elapsedTime);
printf("JSON Time: %.6f seconds\n", $jsonTime);
?>

