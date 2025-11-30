package CK;
import java.net.*;
import java.io.*;
import java.util.*;

/**
 * Client UDP - Ví dụ chuyển đổi từ TCP sang UDP
 */
public class ClientUDP {
    private static final String SERVER_ADDRESS = "localhost";
    private static final int SERVER_PORT = 8888;
    private static final int TIMEOUT = 2000; // 2 giây
    
    public static void main(String[] args) {
        Random random = new Random();
        
        try (DatagramSocket socket = new DatagramSocket()) {
            socket.setSoTimeout(TIMEOUT);
            
            InetAddress serverAddress = InetAddress.getByName(SERVER_ADDRESS);
            
            // Tạo số ngẫu nhiên n
            int n = 2 + random.nextInt((int)Math.pow(10, 9) - 1);
            System.out.println("Gia tri cua n la: " + n);
            
            while (true) {
                try {
                    // Gửi n cho server
                    String data = String.valueOf(n);
                    byte[] sendData = data.getBytes();
                    DatagramPacket sendPacket = new DatagramPacket(
                        sendData, 
                        sendData.length, 
                        serverAddress, 
                        SERVER_PORT
                    );
                    socket.send(sendPacket);
                    
                    // Nhận m từ server
                    byte[] receiveData = new byte[1024];
                    DatagramPacket receivePacket = new DatagramPacket(receiveData, receiveData.length);
                    socket.receive(receivePacket);
                    
                    String response = new String(receivePacket.getData(), 0, receivePacket.getLength());
                    int m = Integer.parseInt(response);
                    System.out.println("So nguyen m la: " + m);
                    
                    // Kiểm tra tính hợp lệ
                    int t = countCoprimes(n);
                    boolean isValid = true;
                    Set<Integer> modValues = new HashSet<>();
                    
                    for (int i = 1; i <= t; i++) {
                        int mod = powerMod(m, i, n);
                        if (!modValues.add(mod)) {
                            isValid = false;
                            System.out.println("So " + m + " gui ve khong hop le");
                            break;
                        }
                    }
                    
                    if (isValid) {
                        System.out.println("So " + m + " gui ve hop le");
                        // Gửi "1" để báo hoàn thành
                        String complete = "1";
                        byte[] completeData = complete.getBytes();
                        DatagramPacket completePacket = new DatagramPacket(
                            completeData,
                            completeData.length,
                            serverAddress,
                            SERVER_PORT
                        );
                        socket.send(completePacket);
                        break;
                    }
                    // Nếu không hợp lệ, quay lại gửi n
                    
                } catch (SocketTimeoutException e) {
                    System.out.println("Timeout! Retrying...");
                    // Có thể retry hoặc xử lý lỗi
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
        int count = 0;
        for (int i = 1; i < n; i++) {
            if (gcd(i, n) == 1) {
                count++;
            }
        }
        return count;
    }
    
    private static int gcd(int a, int b) {
        if (b == 0) return a;
        return gcd(b, a % b);
    }
}

