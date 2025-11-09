import java.io.*;
import java.util.*;

public class ForLoop {
    public static void main(String[] args) throws IOException {
        // Load JSON data
        Utils.JsonDataResult result = Utils.loadJsonData();
        List<Utils.Person> data = result.data;
        double jsonTime = result.jsonTime;
        
        // Start timing (after reading JSON)
        long startTime = System.nanoTime();
        
        // Count adults using for loop with index
        int count = 0;
        for (int i = 0; i < data.size(); i++) {
            if (data.get(i).age >= 18) {
                count++;
            }
        }
        
        // End timing
        long endTime = System.nanoTime();
        double elapsedTime = (endTime - startTime) / 1_000_000_000.0;
        
        System.out.println("Adults: " + count);
        System.out.printf("Time: %.6f seconds%n", elapsedTime);
        System.out.printf("JSON Time: %.6f seconds%n", jsonTime);
    }
}

