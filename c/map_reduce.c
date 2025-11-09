#include <stdio.h>
#include <sys/time.h>
#include "utils.h"

int is_adult(Person *person) {
    return person->age >= 18;
}

int main() {
    struct timeval start, end;
    
    // Load JSON data
    JsonDataResult result = load_json_data();
    if (result.data == NULL) {
        return 1;
    }
    
    Person *data = result.data;
    int array_size = result.count;
    double json_time = result.json_time;
    
    // Start timing (after reading JSON)
    gettimeofday(&start, NULL);
    
    // Count adults using map/reduce approach (functional style)
    int count = 0;
    for (int j = 0; j < array_size; j++) {
        count += is_adult(&data[j]);
    }
    
    // End timing
    gettimeofday(&end, NULL);
    double elapsed_time = (end.tv_sec - start.tv_sec) + 
                          (end.tv_usec - start.tv_usec) / 1000000.0;
    
    printf("Adults: %d\n", count);
    printf("Time: %.6f seconds\n", elapsed_time);
    printf("JSON Time: %.6f seconds\n", json_time);
    
    // Cleanup
    free_json_data_result(&result);
    
    return 0;
}

