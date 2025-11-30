package CK;
import java.io.*;
import java.net.*;
import java.util.*;

public class Client {
    public static void main(String[] args) {
        final String serverAddress = "localhost";
        final int serverPort = 8888;
        Random random = new Random();
        
        try (Socket socket = new Socket(serverAddress, serverPort);
             PrintWriter out = new PrintWriter(socket.getOutputStream(), true);
             BufferedReader in = new BufferedReader(
                     new InputStreamReader(socket.getInputStream()))) {
            
            int n = 2 + random.nextInt((int)Math.pow(10, 9) - 1);
            System.out.println("Gia tri cua n la: " + n);
            
            while (true) {
                out.println(n);
                
                String serverResponse = in.readLine();
                if (serverResponse == null) break;
                
                int m = Integer.parseInt(serverResponse);
                System.out.println("So nguyen m la: " + m);
                
                int t = countCoprimes(n);
                System.out.println("Gia tri cua t la: " + t);
                
                boolean isValid = true;
                Set<Integer> modValues = new HashSet<>();
                
                for (int i = 1; i <= t; i++) {
                    int mod = powerMod(m, i, n);
                    if (!modValues.add(mod)) {
                        isValid = false;
                        System.out.println("so " + m + " gui ve khong hop le");
                        break;
                    }
                }
                
                if (isValid) {
                    System.out.println("Số " + m + " gui ve hop le");
                    out.println("1");
                    break;
                }
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
    
    private static int powerMod(int base, int exp, int mod) {
        long result = 1;
        long b = base % mod;
        while (exp > 0) {
            if (exp % 2 == 1) {
                result = (result * b) % mod;
            }
            b = (b * b) % mod;
            exp /= 2;
        }
        return (int) result;
    }
    
    private static int countCoprimes(int n) {
        if (n == 1) return 1;
        
        int result = n;
        int temp = n;
        
        for (int i = 2; i * i <= temp; i++) {
            if (temp % i == 0) {
                while (temp % i == 0) {
                    temp /= i;
                }
                result = result / i * (i - 1);
            }
        }
        
        if (temp > 1) {
            result = result / temp * (temp - 1);
        }
        
        return result;
    }
}

