#include "utils.h"

JsonDataResult load_json_data(void) {
    JsonDataResult result = {NULL, 0, 0.0};
    struct timeval json_start, json_end;
    
    // Get data file from environment or use default
    const char *data_file = getenv("DATA_FILE");
    if (data_file == NULL || strlen(data_file) == 0) {
        data_file = "../data/people_100k.json";
    }
    
    // Measure JSON parsing time
    gettimeofday(&json_start, NULL);
    
    FILE *file = fopen(data_file, "r");
    if (!file) {
        fprintf(stderr, "Error opening file: %s\n", data_file);
        return result;
    }
    
    fseek(file, 0, SEEK_END);
    long length = ftell(file);
    fseek(file, 0, SEEK_SET);
    
    char *json_content = (char *)malloc(length + 1);
    size_t bytes_read = fread(json_content, 1, length, file);
    json_content[bytes_read] = '\0';
    fclose(file);
    
    cJSON *json = cJSON_Parse(json_content);
    if (!json) {
        fprintf(stderr, "Error parsing JSON\n");
        free(json_content);
        return result;
    }
    free(json_content);
    
    int array_size = cJSON_GetArraySize(json);
    Person *data = (Person *)malloc(array_size * sizeof(Person));
    
    // Optimize: parse directly using ArrayForEach
    cJSON *item = NULL;
    int i = 0;
    cJSON_ArrayForEach(item, json) {
        cJSON *name_obj = cJSON_GetObjectItemCaseSensitive(item, "name");
        cJSON *age_obj = cJSON_GetObjectItemCaseSensitive(item, "age");
        
        if (cJSON_IsString(name_obj) && cJSON_IsNumber(age_obj)) {
            data[i].name = strdup(name_obj->valuestring);
            data[i].age = (int)age_obj->valuedouble;
            i++;
        }
    }
    
    gettimeofday(&json_end, NULL);
    double json_time = (json_end.tv_sec - json_start.tv_sec) + 
                       (json_end.tv_usec - json_start.tv_usec) / 1000000.0;
    
    cJSON_Delete(json);
    
    result.data = data;
    result.count = i;
    result.json_time = json_time;
    
    return result;
}

void free_json_data_result(JsonDataResult *result) {
    if (result && result->data) {
        for (int i = 0; i < result->count; i++) {
            free(result->data[i].name);
        }
        free(result->data);
        result->data = NULL;
        result->count = 0;
    }
}

