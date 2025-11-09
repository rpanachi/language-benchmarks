#ifndef UTILS_H
#define UTILS_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/time.h>
#include "cjson/cJSON.h"

typedef struct {
    char *name;
    int age;
} Person;

typedef struct {
    Person *data;
    int count;
    double json_time;
} JsonDataResult;

/**
 * Load and parse JSON data file.
 * Returns JsonDataResult with data, count, and json_time (parsing time in seconds).
 * Caller is responsible for freeing the returned data using free_json_data_result().
 */
JsonDataResult load_json_data(void);

/**
 * Free the memory allocated by load_json_data().
 */
void free_json_data_result(JsonDataResult *result);

#endif /* UTILS_H */

