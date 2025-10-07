#!/bin/bash

# Test VLESS connection script

echo "🧪 Testing VLESS Connection"
echo "==========================="
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if Xray is running
if ! pgrep -x "xray" > /dev/null; then
    echo -e "${RED}❌ Xray is not running${NC}"
    echo "Please start the VPN client first"
    exit 1
fi

echo -e "${GREEN}✅ Xray is running${NC}"
echo ""

# Check SOCKS5 port
echo "🔍 Checking SOCKS5 proxy (port 10808)..."
if lsof -i :10808 > /dev/null 2>&1; then
    echo -e "${GREEN}✅ SOCKS5 port is open${NC}"
else
    echo -e "${RED}❌ SOCKS5 port is not listening${NC}"
    exit 1
fi

# Check HTTP port
echo "🔍 Checking HTTP proxy (port 10809)..."
if lsof -i :10809 > /dev/null 2>&1; then
    echo -e "${GREEN}✅ HTTP port is open${NC}"
else
    echo -e "${RED}❌ HTTP port is not listening${NC}"
    exit 1
fi

echo ""
echo "🌐 Testing internet connection through proxy..."
echo ""

# Test without proxy
echo "Your IP without VPN:"
NO_PROXY_IP=$(curl -s https://api.ipify.org)
echo -e "${YELLOW}$NO_PROXY_IP${NC}"

echo ""

# Test with SOCKS5 proxy
echo "Your IP with VPN (SOCKS5):"
PROXY_IP=$(curl -s --socks5 127.0.0.1:10808 https://api.ipify.org)
if [ $? -eq 0 ]; then
    echo -e "${GREEN}$PROXY_IP${NC}"
else
    echo -e "${RED}Failed to connect through proxy${NC}"
    exit 1
fi

echo ""

# Compare IPs
if [ "$NO_PROXY_IP" != "$PROXY_IP" ]; then
    echo -e "${GREEN}✅ VPN is working! Your IP has changed.${NC}"
else
    echo -e "${YELLOW}⚠️  Warning: IP is the same. VPN might not be routing traffic.${NC}"
fi

echo ""
echo "🎉 Connection test complete!"

