#!/bin/bash

# Script giải phóng port 55555 một cách mạnh mẽ

PORT=${1:-8888}  # Sử dụng tham số đầu vào hoặc mặc định 8888
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  FORCE KILL PORT $PORT${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Phương pháp 1: Kill bằng lsof
echo -e "${YELLOW}[1] Đang kill bằng lsof...${NC}"
pids=$(lsof -ti:$PORT 2>/dev/null)
if [ ! -z "$pids" ]; then
    echo "  Tìm thấy PIDs: $pids"
    echo $pids | xargs kill -9 2>/dev/null
    echo -e "${GREEN}  ✓ Đã kill${NC}"
else
    echo -e "${GREEN}  ✓ Không có process nào${NC}"
fi

sleep 1

# Phương pháp 2: Kill tất cả Java processes liên quan
echo -e "${YELLOW}[2] Đang kill tất cả Java Server/Client processes...${NC}"
pkill -9 -f "CK.Server" 2>/dev/null
pkill -9 -f "CK.Client" 2>/dev/null
pkill -9 -f "CK.ServerUDP" 2>/dev/null
pkill -9 -f "CK.ClientUDP" 2>/dev/null
pkill -9 -f "java.*Server" 2>/dev/null
pkill -9 -f "java.*Client" 2>/dev/null
echo -e "${GREEN}  ✓ Đã kill${NC}"

sleep 1

# Phương pháp 3: Kill bằng netstat (nếu có)
if command -v netstat &> /dev/null; then
    echo -e "${YELLOW}[3] Đang kiểm tra bằng netstat...${NC}"
    netstat_pids=$(netstat -anv | grep ":$PORT" | awk '{print $9}' | grep -v "^$" | sort -u)
    if [ ! -z "$netstat_pids" ]; then
        echo "  Tìm thấy PIDs: $netstat_pids"
        echo $netstat_pids | xargs kill -9 2>/dev/null
        echo -e "${GREEN}  ✓ Đã kill${NC}"
    else
        echo -e "${GREEN}  ✓ Không có process nào${NC}"
    fi
fi

sleep 2

# Kiểm tra lại
echo ""
echo -e "${YELLOW}[4] Đang kiểm tra lại port $PORT...${NC}"
if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo -e "${RED}✗ Vẫn còn process sử dụng port $PORT${NC}"
    echo ""
    echo "Chi tiết:"
    lsof -i :$PORT
    echo ""
    echo -e "${YELLOW}Thử kill thủ công bằng PID trên:${NC}"
    lsof -ti:$PORT | while read pid; do
        echo "  kill -9 $pid"
        kill -9 $pid 2>/dev/null
    done
    sleep 2
else
    echo -e "${GREEN}✓ Port $PORT đã được giải phóng hoàn toàn${NC}"
fi

# Kiểm tra lần cuối
echo ""
if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo -e "${RED}✗ KHÔNG THỂ giải phóng port $PORT${NC}"
    echo -e "${YELLOW}Vui lòng thử:${NC}"
    echo "  1. Khởi động lại terminal"
    echo "  2. Hoặc khởi động lại máy"
    exit 1
else
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  ✓ PORT $PORT ĐÃ SẴN SÀNG${NC}"
    echo -e "${GREEN}========================================${NC}"
    exit 0
fi

