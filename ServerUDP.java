package CK;
import java.net.*;
import java.io.*;
import java.util.concurrent.*;

/**
 * Server UDP - Ví dụ chuyển đổi từ TCP sang UDP
 * Lưu ý: Đây là ví dụ minh họa, cần xử lý thêm về mất gói tin và thứ tự
 */
public class ServerUDP {
    private static final int PORT = 8888;
    private static final int TIMEOUT = 1000; // 1 giây
    
    public static void main(String[] args) {
        DatagramSocket socket = null;
        try {
            socket = new DatagramSocket(null);
            // Cho phép reuse address để tránh lỗi "Address already in use"
            socket.setReuseAddress(true);
            socket.bind(new java.net.InetSocketAddress(PORT));
            socket.setSoTimeout(TIMEOUT);
            System.out.println("UDP Server is listening on port " + PORT);
            
            // Map để lưu trạng thái của các client
            ConcurrentHashMap<String, Integer> clientAttempts = new ConcurrentHashMap<>();
            
            while (true) {
                try {
                    // Nhận packet
                    byte[] buffer = new byte[1024];
                    DatagramPacket receivePacket = new DatagramPacket(buffer, buffer.length);
                    socket.receive(receivePacket);
                    
                    // Lấy thông tin client
                    InetAddress clientAddress = receivePacket.getAddress();
                    int clientPort = receivePacket.getPort();
                    String clientKey = clientAddress.getHostAddress() + ":" + clientPort;
                    
                    // Parse dữ liệu nhận được
                    String data = new String(receivePacket.getData(), 0, receivePacket.getLength());
                    int n = Integer.parseInt(data);
                    
                    if (n == 1) {
                        // Client báo hoàn thành
                        clientAttempts.remove(clientKey);
                        continue;
                    }
                    
                    // Tăng số lần thử
                    int attempts = clientAttempts.getOrDefault(clientKey, 0);
                    if (attempts >= 10) {
                        continue; // Đã thử quá 10 lần
                    }
                    clientAttempts.put(clientKey, attempts + 1);
                    
                    // Tìm số m hợp lệ
                    int m = findValidM(n);
                    
                    // Gửi m về client
                    String response = String.valueOf(m);
                    byte[] responseData = response.getBytes();
                    DatagramPacket sendPacket = new DatagramPacket(
                        responseData, 
                        responseData.length, 
                        clientAddress, 
                        clientPort
                    );
                    socket.send(sendPacket);
                    
                } catch (SocketTimeoutException e) {
                    // Timeout - tiếp tục chờ packet mới
                    continue;
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            if (socket != null && !socket.isClosed()) {
                socket.close();
            }
        }
    }
    
    private static int findValidM(int n) {
        int t = countCoprimes(n);
        for (int m = 2; m < n; m++) {
            if (isValidM(m, n, t)) {
                return m;
            }
        }
        return 2 + (int)(Math.random() * (n - 2));
    }
    
    private static boolean isValidM(int m, int n, int t) {
        java.util.Set<Integer> modValues = new java.util.HashSet<>();
        for (int i = 1; i <= t; i++) {
            int mod = powerMod(m, i, n);
            if (!modValues.add(mod)) {
                return false;
            }
        }
        return true;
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

