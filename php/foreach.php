<?php
require_once __DIR__ . '/utils.php';

// Load JSON data
$result = loadJsonData();
$data = $result['data'];
$jsonTime = $result['jsonTime'];

// Start timing (after reading JSON)
$startTime = microtime(true);

// Count adults using foreach/iterator
$count = 0;
foreach ($data as $person) {
    if ($person['age'] >= 18) {
        $count++;
    }
}

// End timing
$elapsedTime = microtime(true) - $startTime;

echo "Adults: $count\n";
printf("Time: %.6f seconds\n", $elapsedTime);
printf("JSON Time: %.6f seconds\n", $jsonTime);
?>

