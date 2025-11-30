#!/bin/bash

# Script chạy riêng Câu 2 - UDP

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}[CÂU 2] Chạy chương trình UDP${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Biên dịch
echo "Đang biên dịch..."
javac -d . ServerUDP.java ClientUDP.java
if [ $? -ne 0 ]; then
    echo "Lỗi biên dịch!"
    exit 1
fi

# Kiểm tra và giải phóng port
PORT=8888
echo "Đang kiểm tra port $PORT..."
for i in {1..5}; do
    if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
        if [ $i -eq 1 ]; then
            echo "Port $PORT đang được sử dụng. Đang dừng..."
        fi
        pids=$(lsof -ti:$PORT 2>/dev/null)
        if [ ! -z "$pids" ]; then
            echo $pids | xargs kill -9 2>/dev/null
        fi
        pkill -9 -f "java.*Server" 2>/dev/null
        pkill -9 -f "java.*Client" 2>/dev/null
        sleep 2
    else
        break
    fi
done

if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo "Lỗi: Không thể giải phóng port $PORT"
    echo "Các process đang sử dụng port:"
    lsof -i :$PORT
    exit 1
fi

# Chạy Server
echo -e "${GREEN}Khởi động Server UDP...${NC}"
java CK.ServerUDP &
SERVER_PID=$!
sleep 2

# Chạy Client với timeout
echo -e "${GREEN}Chạy Client UDP...${NC}"
echo ""
timeout 10 java CK.ClientUDP

# Dừng Server
kill $SERVER_PID 2>/dev/null
wait $SERVER_PID 2>/dev/null

echo ""
echo -e "${GREEN}Hoàn thành!${NC}"

