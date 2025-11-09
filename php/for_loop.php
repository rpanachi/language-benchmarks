<?php
require_once __DIR__ . '/utils.php';

// Load JSON data
$result = loadJsonData();
$data = $result['data'];
$jsonTime = $result['jsonTime'];

// Start timing (after reading JSON)
$startTime = microtime(true);

// Count adults using for loop with index
$count = 0;
for ($i = 0; $i < count($data); $i++) {
    if ($data[$i]['age'] >= 18) {
        $count++;
    }
}

// End timing
$elapsedTime = microtime(true) - $startTime;

echo "Adults: $count\n";
printf("Time: %.6f seconds\n", $elapsedTime);
printf("JSON Time: %.6f seconds\n", $jsonTime);
?>

