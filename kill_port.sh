#!/bin/bash

# Script giải phóng port 55555

PORT=${1:-8888}  # Sử dụng tham số đầu vào hoặc mặc định 8888
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}Đang kiểm tra port $PORT...${NC}"

# Kiểm tra port có đang được sử dụng không
if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo -e "${YELLOW}Port $PORT đang được sử dụng bởi:${NC}"
    lsof -i :$PORT
    
    echo ""
    echo -e "${YELLOW}Đang kill các process...${NC}"
    
    # Kill processes sử dụng port
    pids=$(lsof -ti:$PORT 2>/dev/null)
    if [ ! -z "$pids" ]; then
        echo "Killing PIDs: $pids"
        echo $pids | xargs kill -9 2>/dev/null
    fi
    
    # Kill các Java processes liên quan
    echo "Killing Java Server/Client processes..."
    pkill -9 -f "java.*Server" 2>/dev/null
    pkill -9 -f "java.*Client" 2>/dev/null
    
    sleep 2
    
    # Kiểm tra lại
    if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
        echo -e "${RED}✗ Vẫn còn process sử dụng port $PORT${NC}"
        echo "Các process còn lại:"
        lsof -i :$PORT
        exit 1
    else
        echo -e "${GREEN}✓ Port $PORT đã được giải phóng${NC}"
    fi
else
    echo -e "${GREEN}✓ Port $PORT không được sử dụng${NC}"
fi

