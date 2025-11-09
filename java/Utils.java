import java.io.*;
import java.nio.file.*;
import com.google.gson.*;
import com.google.gson.reflect.TypeToken;
import java.util.*;
import java.lang.reflect.Type;

public class Utils {
    public static class Person {
        String name;
        int age;
    }
    
    public static class JsonDataResult {
        List<Person> data;
        double jsonTime;
        
        public JsonDataResult(List<Person> data, double jsonTime) {
            this.data = data;
            this.jsonTime = jsonTime;
        }
    }
    
    /**
     * Load and parse JSON data file.
     * Returns JsonDataResult with data and jsonTime (parsing time in seconds).
     */
    public static JsonDataResult loadJsonData() throws IOException {
        // Get data file from environment or use default
        String dataFile = System.getenv("DATA_FILE");
        if (dataFile == null || dataFile.isEmpty()) {
            dataFile = "../data/people_100k.json";
        }
        
        // Measure JSON parsing time
        long jsonStart = System.nanoTime();
        String jsonContent = new String(Files.readAllBytes(Paths.get(dataFile)));
        Gson gson = new Gson();
        Type listType = new TypeToken<List<Person>>(){}.getType();
        List<Person> data = gson.fromJson(jsonContent, listType);
        double jsonTime = (System.nanoTime() - jsonStart) / 1_000_000_000.0;
        
        return new JsonDataResult(data, jsonTime);
    }
}

