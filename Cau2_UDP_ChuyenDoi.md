# Câu 2: Chuyển đổi từ TCP sang UDP

## Các công việc cần làm khi chuyển chương trình từ TCP sang UDP:

### 1. **Thay đổi Socket API**
   - **TCP**: Sử dụng `ServerSocket` và `Socket`
   - **UDP**: Sử dụng `DatagramSocket` và `DatagramPacket`

### 2. **Thay đổi cách gửi/nhận dữ liệu**
   - **TCP**: Sử dụng `InputStream`/`OutputStream` hoặc `BufferedReader`/`PrintWriter`
   - **UDP**: Sử dụng `DatagramPacket` với mảng byte để gửi/nhận

### 3. **Xử lý kết nối không trạng thái (Connectionless)**
   - **TCP**: Có kết nối trước, đảm bảo thứ tự và độ tin cậy
   - **UDP**: Không có kết nối, cần lưu trữ địa chỉ client trong mỗi packet

### 4. **Xử lý mất gói tin và thứ tự**
   - **TCP**: Tự động đảm bảo thứ tự và độ tin cậy
   - **UDP**: Cần tự xử lý:
     - Kiểm tra mất gói tin
     - Xử lý gói tin đến không đúng thứ tự
     - Có thể cần thêm sequence number

### 5. **Xử lý timeout**
   - **TCP**: Có timeout mặc định cho kết nối
   - **UDP**: Cần set timeout cho `DatagramSocket` bằng `setSoTimeout()`

### 6. **Xử lý địa chỉ client**
   - **TCP**: Địa chỉ client được lưu trong Socket
   - **UDP**: Cần lưu `InetAddress` và port từ mỗi `DatagramPacket` nhận được

### 7. **Xử lý đóng kết nối**
   - **TCP**: Có phương thức `close()` rõ ràng
   - **UDP**: Không có khái niệm đóng kết nối, chỉ cần đóng `DatagramSocket`

### 8. **Xử lý dữ liệu**
   - **TCP**: Dữ liệu dạng stream
   - **UDP**: Dữ liệu dạng packet, cần chuyển đổi String ↔ byte[]

### 9. **Xử lý đa luồng**
   - **TCP**: Mỗi client một Socket riêng, dễ xử lý đa luồng
   - **UDP**: Cần quản lý nhiều client qua một DatagramSocket, có thể dùng Map để lưu trạng thái

### 10. **Đảm bảo phản hồi trong 1 giây**
   - Cần set timeout cho socket
   - Có thể cần tối ưu thuật toán tìm m để đảm bảo thời gian phản hồi

