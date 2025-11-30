#!/bin/bash

# Script chạy tất cả các câu trong đề thi
# Màu sắc cho output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  ĐỀ THI CUỐI KỲ LẬP TRÌNH MẠNG${NC}"
echo -e "${BLUE}  Đề 2 - Chạy tất cả các câu${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Tạo thư mục output nếu chưa có
mkdir -p output

# Port mặc định
DEFAULT_PORT=8888

# Hàm kiểm tra và giải phóng port
check_port() {
    local port=$1
    local max_attempts=5
    local attempt=0
    
    while [ $attempt -lt $max_attempts ]; do
        if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1 ; then
            if [ $attempt -eq 0 ]; then
                echo -e "${YELLOW}Port $port đang được sử dụng. Đang dừng process...${NC}"
            fi
            
            # Kill tất cả processes sử dụng port
            local pids=$(lsof -ti:$port 2>/dev/null)
            if [ ! -z "$pids" ]; then
                echo "  Đang kill PIDs: $pids"
                echo $pids | xargs kill -9 2>/dev/null
            fi
            
            # Kill các Java processes liên quan
            pkill -9 -f "java.*Server" 2>/dev/null
            pkill -9 -f "java.*Client" 2>/dev/null
            
            sleep 2
            attempt=$((attempt + 1))
        else
            if [ $attempt -gt 0 ]; then
                echo -e "${GREEN}✓ Port $port đã được giải phóng${NC}"
            fi
            return 0
        fi
    done
    
    # Nếu vẫn còn bị chiếm dụng sau nhiều lần thử
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1 ; then
        echo -e "${RED}✗ Không thể giải phóng port $port sau $max_attempts lần thử${NC}"
        echo -e "${YELLOW}Vui lòng kill thủ công các process đang sử dụng port:${NC}"
        lsof -i :$port
        return 1
    fi
    
    return 0
}

# Hàm cleanup khi script bị dừng
cleanup() {
    echo -e "\n${YELLOW}Đang dọn dẹp...${NC}"
    pkill -9 -f "java.*Server" 2>/dev/null
    pkill -9 -f "java.*Client" 2>/dev/null
    # Giải phóng port
    lsof -ti:55555 | xargs kill -9 2>/dev/null
    sleep 1
    exit 0
}

trap cleanup SIGINT SIGTERM

# ============================================
# BƯỚC 1: BIÊN DỊCH TẤT CẢ CÁC FILE
# ============================================
echo -e "${GREEN}[BƯỚC 1] Biên dịch các file Java...${NC}"
echo ""

# Tạo thư mục CK nếu chưa có
mkdir -p CK

# Biên dịch các file
echo "Đang biên dịch Server.java..."
javac -d . Server.java 2>&1 | tee output/compile_server.log
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Server.java biên dịch thành công${NC}"
else
    echo -e "${RED}✗ Lỗi biên dịch Server.java${NC}"
    exit 1
fi

echo "Đang biên dịch Client.java..."
javac -d . Client.java 2>&1 | tee output/compile_client.log
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Client.java biên dịch thành công${NC}"
else
    echo -e "${RED}✗ Lỗi biên dịch Client.java${NC}"
    exit 1
fi

echo "Đang biên dịch ServerUDP.java..."
javac -d . ServerUDP.java 2>&1 | tee output/compile_serverudp.log
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ ServerUDP.java biên dịch thành công${NC}"
else
    echo -e "${YELLOW}⚠ Lỗi biên dịch ServerUDP.java (có thể bỏ qua)${NC}"
fi

echo "Đang biên dịch ClientUDP.java..."
javac -d . ClientUDP.java 2>&1 | tee output/compile_clientudp.log
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ ClientUDP.java biên dịch thành công${NC}"
else
    echo -e "${YELLOW}⚠ Lỗi biên dịch ClientUDP.java (có thể bỏ qua)${NC}"
fi

echo ""
echo -e "${GREEN}Hoàn thành biên dịch!${NC}"
echo ""

# ============================================
# BƯỚC 2: CHẠY CÂU 1 - TCP
# ============================================
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}[CÂU 1] Chạy chương trình TCP${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Kiểm tra và giải phóng port
if ! check_port $DEFAULT_PORT; then
    echo -e "${YELLOW}Đang thử giải phóng port bằng force_kill_port.sh...${NC}"
    ./force_kill_port.sh $DEFAULT_PORT > /dev/null 2>&1
    sleep 2
    if ! check_port $DEFAULT_PORT; then
        echo -e "${RED}Không thể tiếp tục. Vui lòng giải phóng port $DEFAULT_PORT thủ công.${NC}"
        exit 1
    fi
fi

# Chạy Server TCP trong background
echo -e "${GREEN}Đang khởi động Server TCP...${NC}"
java CK.Server > output/server_tcp.log 2>&1 &
SERVER_PID=$!
echo "Server PID: $SERVER_PID"

# Đợi server khởi động và kiểm tra
sleep 3

# Kiểm tra log để xem có lỗi không
if grep -q "BindException\|Address already in use" output/server_tcp.log 2>/dev/null; then
    echo -e "${RED}✗ Server gặp lỗi bind. Đang thử giải phóng port lại...${NC}"
    ./force_kill_port.sh $DEFAULT_PORT > /dev/null 2>&1
    sleep 2
    # Thử chạy lại
    java CK.Server > output/server_tcp.log 2>&1 &
    SERVER_PID=$!
    sleep 3
fi

# Kiểm tra server có chạy không
if ps -p $SERVER_PID > /dev/null; then
    echo -e "${GREEN}✓ Server TCP đã khởi động${NC}"
else
    echo -e "${RED}✗ Server TCP không khởi động được${NC}"
    cat output/server_tcp.log
    exit 1
fi

echo ""
echo -e "${YELLOW}--- Kết quả Client TCP ---${NC}"
echo ""

# Chạy Client TCP
java CK.Client 2>&1 | tee output/client_tcp.log
CLIENT_EXIT_CODE=$?

echo ""
if [ $CLIENT_EXIT_CODE -eq 0 ]; then
    echo -e "${GREEN}✓ Client TCP chạy thành công${NC}"
else
    echo -e "${RED}✗ Client TCP có lỗi${NC}"
fi

# Dừng Server TCP
echo ""
echo -e "${YELLOW}Đang dừng Server TCP...${NC}"
kill $SERVER_PID 2>/dev/null
wait $SERVER_PID 2>/dev/null
sleep 1

echo ""
echo -e "${GREEN}Hoàn thành Câu 1!${NC}"
echo ""

# ============================================
# BƯỚC 3: CHẠY CÂU 2 - UDP (Nếu có)
# ============================================
if [ -f "CK/ServerUDP.class" ] && [ -f "CK/ClientUDP.class" ]; then
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}[CÂU 2] Chạy chương trình UDP${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""

    # Kiểm tra và giải phóng port
    if ! check_port $DEFAULT_PORT; then
        echo -e "${YELLOW}Đang thử giải phóng port bằng force_kill_port.sh...${NC}"
        ./force_kill_port.sh $DEFAULT_PORT > /dev/null 2>&1
        sleep 2
        if ! check_port $DEFAULT_PORT; then
            echo -e "${RED}Không thể tiếp tục. Vui lòng giải phóng port $DEFAULT_PORT thủ công.${NC}"
            continue
        fi
    fi

    # Chạy Server UDP trong background
    echo -e "${GREEN}Đang khởi động Server UDP...${NC}"
    java CK.ServerUDP > output/server_udp.log 2>&1 &
    SERVER_UDP_PID=$!
    echo "Server UDP PID: $SERVER_UDP_PID"

    # Đợi server khởi động và kiểm tra
    sleep 3

    # Kiểm tra server có chạy không
    if ps -p $SERVER_UDP_PID > /dev/null; then
        echo -e "${GREEN}✓ Server UDP đã khởi động${NC}"
    else
        echo -e "${RED}✗ Server UDP không khởi động được${NC}"
        cat output/server_udp.log
    fi

    echo ""
    echo -e "${YELLOW}--- Kết quả Client UDP ---${NC}"
    echo ""

    # Chạy Client UDP với timeout
    timeout 10 java CK.ClientUDP 2>&1 | tee output/client_udp.log
    CLIENT_UDP_EXIT_CODE=$?

    echo ""
    if [ $CLIENT_UDP_EXIT_CODE -eq 0 ] || [ $CLIENT_UDP_EXIT_CODE -eq 124 ]; then
        echo -e "${GREEN}✓ Client UDP đã chạy${NC}"
    else
        echo -e "${YELLOW}⚠ Client UDP có thể có lỗi hoặc timeout${NC}"
    fi

    # Dừng Server UDP
    echo ""
    echo -e "${YELLOW}Đang dừng Server UDP...${NC}"
    kill $SERVER_UDP_PID 2>/dev/null
    wait $SERVER_UDP_PID 2>/dev/null
    sleep 1

    echo ""
    echo -e "${GREEN}Hoàn thành Câu 2!${NC}"
    echo ""
fi

# ============================================
# BƯỚC 4: HIỂN THỊ LOG FILES
# ============================================
echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}[TỔNG KẾT] Log files${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

echo -e "${YELLOW}Các file log đã được lưu trong thư mục output/:${NC}"
ls -lh output/ | tail -n +2

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  HOÀN THÀNH TẤT CẢ CÁC CÂU!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Hiển thị một số log quan trọng
echo -e "${YELLOW}--- Server TCP Log (10 dòng cuối) ---${NC}"
tail -n 10 output/server_tcp.log 2>/dev/null || echo "Không có log"
echo ""

echo -e "${YELLOW}--- Client TCP Log (10 dòng cuối) ---${NC}"
tail -n 10 output/client_tcp.log 2>/dev/null || echo "Không có log"
echo ""

