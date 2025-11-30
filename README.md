# Đề Thi Cuối Kỳ Lập Trình Mạng - Đề 2

## Cấu trúc thư mục

```
final_exam/
├── Server.java              # Code Server TCP (Câu 1)
├── Client.java              # Code Client TCP (Câu 1)
├── ServerUDP.java           # Code Server UDP (Ví dụ Câu 2)
├── ClientUDP.java           # Code Client UDP (Ví dụ Câu 2)
├── Cau2_UDP_ChuyenDoi.md    # Mô tả chuyển đổi TCP sang UDP (Câu 2)
├── Cau3_RequestTimeout.java # Code xử lý request timeout (Câu 3)
└── README.md                # File này
```

## Câu 1: Chương trình TCP (3 điểm)

### Server
- Lắng nghe trên port 55555
- Xử lý đa luồng cho mỗi client
- Nhận số n từ client
- Tìm số nguyên m hợp lệ và gửi lại cho client
- Phản hồi trong vòng 1 giây

### Client
- Kết nối đến server
- Tạo số ngẫu nhiên n trong đoạn [2, 10^9]
- Gửi n cho server
- Nhận m từ server và kiểm tra tính hợp lệ
- Gửi "1" nếu m hợp lệ

### Cách chạy:

1. **Biên dịch:**
```bash
javac -d . Server.java Client.java
```

2. **Chạy Server:**
```bash
java CK.Server
```

3. **Chạy Client (terminal khác):**
```bash
java CK.Client
```

## Câu 2: Chuyển đổi TCP sang UDP (2 điểm)

Xem file `Cau2_UDP_ChuyenDoi.md` để biết chi tiết các công việc cần làm.

### Code ví dụ UDP:
- `ServerUDP.java` - Server UDP
- `ClientUDP.java` - Client UDP

**Lưu ý:** Code UDP là ví dụ minh họa. Trong thực tế cần xử lý thêm:
- Mất gói tin
- Gói tin đến không đúng thứ tự
- Sequence number để đảm bảo tính nhất quán

## Câu 3: Xử lý Request Timeout (5 điểm)

### Câu 3c: Xử lý request với thời gian lớn

**Giải pháp:** Sử dụng `AsyncContext` trong Servlet để xử lý bất đồng bộ.

**Code mẫu:** Xem file `Cau3_RequestTimeout.java`

**Các điểm chính:**
1. Sử dụng `request.startAsync()` để bắt đầu xử lý bất đồng bộ
2. Set timeout = 0 để không giới hạn thời gian
3. Submit task vào thread pool để xử lý
4. Gọi `asyncContext.complete()` khi hoàn thành

## Cách chạy nhanh

### Chạy tất cả các câu:
```bash
./run_all.sh
```

### Chạy từng câu riêng:
```bash
# Câu 1 - TCP
./run_cau1.sh

# Câu 2 - UDP
./run_cau2.sh
```

### Giải phóng port nếu bị lỗi:
```bash
# Nếu gặp lỗi "Address already in use"
./kill_port.sh

# Hoặc dùng script mạnh hơn
./force_kill_port.sh
```

**Lưu ý:** Code đã được cải thiện với `setReuseAddress(true)` để tránh lỗi "Address already in use"

### Chạy thủ công:

**Câu 1 - TCP:**
```bash
# Terminal 1: Chạy Server
javac -d . Server.java
java CK.Server

# Terminal 2: Chạy Client
javac -d . Client.java
java CK.Client
```

**Câu 2 - UDP:**
```bash
# Terminal 1: Chạy Server UDP
javac -d . ServerUDP.java
java CK.ServerUDP

# Terminal 2: Chạy Client UDP
javac -d . ClientUDP.java
java CK.ClientUDP
```

## Lưu ý

- Đảm bảo đã cài đặt Java JDK
- Port mặc định: **8888** (đã đổi từ 55555)
- Script sẽ tự động giải phóng port nếu bị chiếm dụng
- Có thể thay đổi port trong các file Java nếu cần
- Kết quả sẽ được in ra terminal và lưu vào thư mục `output/`
- Đối với Câu 3, cần cấu hình web.xml để enable async support

