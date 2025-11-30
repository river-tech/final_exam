package CK;
import java.io.*;
import java.net.*;
import java.util.concurrent.*;

public class Server {
    private static final int MAX_CONCURRENT_CLIENTS = 10;
    private static final ExecutorService threadPool = Executors.newFixedThreadPool(MAX_CONCURRENT_CLIENTS);
    
    public static void main(String[] args) {
        final int serverPort = 8888;
        ServerSocket serverSocket = null;
        try {
            serverSocket = new ServerSocket();
            serverSocket.setReuseAddress(true);
            serverSocket.bind(new java.net.InetSocketAddress(serverPort));
            System.out.println("Server is listening on port " + serverPort);
            System.out.println("Max concurrent clients: " + MAX_CONCURRENT_CLIENTS);
            
            while (true) {
                Socket clientSocket = serverSocket.accept();
                System.out.println("New client connected from: " + clientSocket.getInetAddress());
                
                ClientHandler handler = new ClientHandler(clientSocket);
                threadPool.submit(handler);
            }
        } catch (IOException e) {
            e.printStackTrace();
        } finally {
            try {
                if (serverSocket != null && !serverSocket.isClosed()) {
                    serverSocket.close();
                }
                threadPool.shutdown();
                try {
                    if (!threadPool.awaitTermination(5, TimeUnit.SECONDS)) {
                        threadPool.shutdownNow();
                    }
                } catch (InterruptedException e) {
                    threadPool.shutdownNow();
                }
            } catch (IOException e) {
                e.printStackTrace();
            }
        }
    }
    
    private static class ClientHandler implements Runnable {
        private final Socket clientSocket;
        
        public ClientHandler(Socket socket) {
            this.clientSocket = socket;
        }
        
        @Override
        public void run() {
            try (BufferedReader in = new BufferedReader(
                    new InputStreamReader(clientSocket.getInputStream()));
                 PrintWriter out = new PrintWriter(clientSocket.getOutputStream(), true)) {
                
                boolean receivedOne = false;
                for (int attempt = 0; attempt < 10; attempt++) {
                    String inputLine = in.readLine();
                    if (inputLine == null) {
                        break;
                    }
                    
                    int n = Integer.parseInt(inputLine);
                    
                    if (n == 1) {
                        receivedOne = true;
                        break;
                    }
                    
                    int m = guessM(n);
                    out.println(m);
                }
            } catch (IOException e) {
            } catch (NumberFormatException e) {
            } finally {
                try {
                    clientSocket.close();
                } catch (IOException e) {
                }
            }
        }
        
        private int guessM(int n) {
            return 2 + (int)(Math.random() * (n - 2));
        }
    }
}

