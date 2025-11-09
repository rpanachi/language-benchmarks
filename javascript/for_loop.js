#!/usr/bin/env node
const { loadJsonData } = require('./utils');

// Load JSON data
const { data, jsonTime } = loadJsonData();

// Start timing (after reading JSON)
const startTime = process.hrtime.bigint();

// Count adults using for loop with index
let count = 0;
for (let i = 0; i < data.length; i++) {
    if (data[i].age >= 18) {
        count++;
    }
}

// End timing
const endTime = process.hrtime.bigint();
const elapsedTime = Number(endTime - startTime) / 1000000000;

console.log(`Adults: ${count}`);
console.log(`Time: ${elapsedTime.toFixed(6)} seconds`);
console.log(`JSON Time: ${jsonTime.toFixed(6)} seconds`);

