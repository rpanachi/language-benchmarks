const fs = require('fs');

/**
 * Load and parse JSON data file.
 * Returns object with data and jsonTime (parsing time in seconds).
 */
function loadJsonData() {
    // Get data file from environment or use default
    const dataFile = process.env.DATA_FILE || '../data/people_100k.json';
    
    // Measure JSON parsing time
    const jsonStart = process.hrtime.bigint();
    const data = JSON.parse(fs.readFileSync(dataFile, 'utf8'));
    const jsonEnd = process.hrtime.bigint();
    const jsonTime = Number(jsonEnd - jsonStart) / 1000000000;
    
    return { data, jsonTime };
}

module.exports = { loadJsonData };

