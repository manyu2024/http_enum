#!/bin/bash

# HTTP/HTTPS Enumeration Automation Script
# Description: Automates initial web application reconnaissance
# Author: [Your Name]
# Usage: ./auto-enum-http.sh <target_ip> <port>

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Banner
echo -e "${BLUE}"
cat << "EOF"
╔═══════════════════════════════════════════╗
║   HTTP/HTTPS Enumeration Automation      ║
║   Automates: nikto, gobuster, whatweb    ║
╚═══════════════════════════════════════════╝
EOF
echo -e "${NC}"

# Check arguments
if [ $# -lt 1 ]; then
    echo -e "${RED}[!] Usage: $0 <target_ip> [port]${NC}"
    echo -e "${YELLOW}[*] Example: $0 10.10.10.10 80${NC}"
    exit 1
fi

TARGET=$1
PORT=${2:-80}  # Default to port 80 if not specified
PROTOCOL="http"

# Determine protocol
if [ "$PORT" -eq 443 ] || [ "$PORT" -eq 8443 ]; then
    PROTOCOL="https"
fi

URL="${PROTOCOL}://${TARGET}:${PORT}"
OUTPUT_DIR="enum_${TARGET}_${PORT}_$(date +%Y%m%d_%H%M%S)"

# Create output directory
mkdir -p "$OUTPUT_DIR"
echo -e "${GREEN}[+] Created output directory: ${OUTPUT_DIR}${NC}"
echo -e "${YELLOW}[*] Target: ${URL}${NC}\n"

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Step 1: Basic HTTP information with curl
echo -e "${BLUE}[*] Step 1: Gathering basic HTTP information...${NC}"
curl -I "$URL" > "$OUTPUT_DIR/http_headers.txt" 2>/dev/null
if [ $? -eq 0 ]; then
    echo -e "${GREEN}[+] HTTP headers saved to ${OUTPUT_DIR}/http_headers.txt${NC}"
    cat "$OUTPUT_DIR/http_headers.txt"
else
    echo -e "${RED}[!] Failed to retrieve HTTP headers${NC}"
fi
echo ""

# Step 2: Technology detection with whatweb
if command_exists whatweb; then
    echo -e "${BLUE}[*] Step 2: Running WhatWeb (technology detection)...${NC}"
    whatweb "$URL" -v > "$OUTPUT_DIR/whatweb.txt"
    echo -e "${GREEN}[+] WhatWeb results saved to ${OUTPUT_DIR}/whatweb.txt${NC}"
    cat "$OUTPUT_DIR/whatweb.txt"
    echo ""
else
    echo -e "${YELLOW}[!] WhatWeb not found. Install: sudo apt install whatweb${NC}\n"
fi

# Step 3: Vulnerability scanning with nikto
if command_exists nikto; then
    echo -e "${BLUE}[*] Step 3: Running Nikto (vulnerability scanner)...${NC}"
    echo -e "${YELLOW}[*] This may take several minutes...${NC}"
    nikto -h "$URL" -o "$OUTPUT_DIR/nikto.txt" -Format txt
    echo -e "${GREEN}[+] Nikto results saved to ${OUTPUT_DIR}/nikto.txt${NC}\n"
else
    echo -e "${YELLOW}[!] Nikto not found. Install: sudo apt install nikto${NC}\n"
fi

# Step 4: Directory brute forcing with gobuster
if command_exists gobuster; then
    echo -e "${BLUE}[*] Step 4: Running Gobuster (directory brute force)...${NC}"
    
    # Check for common wordlists
    if [ -f "/usr/share/wordlists/dirb/common.txt" ]; then
        WORDLIST="/usr/share/wordlists/dirb/common.txt"
    elif [ -f "/usr/share/wordlists/dirbuster/directory-list-2.3-medium.txt" ]; then
        WORDLIST="/usr/share/wordlists/dirbuster/directory-list-2.3-medium.txt"
    else
        echo -e "${RED}[!] No wordlist found. Please specify a wordlist.${NC}"
        WORDLIST=""
    fi
    
    if [ -n "$WORDLIST" ]; then
        echo -e "${YELLOW}[*] Using wordlist: ${WORDLIST}${NC}"
        gobuster dir -u "$URL" -w "$WORDLIST" -o "$OUTPUT_DIR/gobuster.txt" -q
        echo -e "${GREEN}[+] Gobuster results saved to ${OUTPUT_DIR}/gobuster.txt${NC}"
        echo -e "${GREEN}[+] Found directories/files:${NC}"
        cat "$OUTPUT_DIR/gobuster.txt"
        echo ""
    fi
else
    echo -e "${YELLOW}[!] Gobuster not found. Install: sudo apt install gobuster${NC}\n"
fi

# Step 5: Check for robots.txt
echo -e "${BLUE}[*] Step 5: Checking for robots.txt...${NC}"
curl -s "${URL}/robots.txt" > "$OUTPUT_DIR/robots.txt"
if [ -s "$OUTPUT_DIR/robots.txt" ]; then
    echo -e "${GREEN}[+] robots.txt found!${NC}"
    cat "$OUTPUT_DIR/robots.txt"
else
    echo -e "${YELLOW}[!] No robots.txt found${NC}"
    rm "$OUTPUT_DIR/robots.txt"
fi
echo ""

# Step 6: Check for common files
echo -e "${BLUE}[*] Step 6: Checking for common files...${NC}"
COMMON_FILES=("sitemap.xml" "index.php" "index.html" "admin" "login" "dashboard" ".git" ".env" "config.php")

for file in "${COMMON_FILES[@]}"; do
    STATUS=$(curl -s -o /dev/null -w "%{http_code}" "${URL}/${file}")
    if [ "$STATUS" -eq 200 ]; then
        echo -e "${GREEN}[+] Found: ${URL}/${file} (Status: ${STATUS})${NC}"
    elif [ "$STATUS" -eq 301 ] || [ "$STATUS" -eq 302 ]; then
        echo -e "${YELLOW}[*] Redirect: ${URL}/${file} (Status: ${STATUS})${NC}"
    fi
done
echo ""

# Summary
echo -e "${GREEN}╔═══════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║           Enumeration Complete!           ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════╝${NC}"
echo -e "${YELLOW}[*] All results saved in: ${OUTPUT_DIR}/${NC}"
echo -e "${YELLOW}[*] Next steps:${NC}"
echo -e "    1. Review nikto findings for vulnerabilities"
echo -e "    2. Check gobuster results for interesting directories"
echo -e "    3. Manually browse discovered endpoints"
echo -e "    4. Run Burp Suite for manual testing"
echo -e "    5. Check for default credentials on login pages"
echo ""
echo -e "${BLUE}[*] Happy Hunting! 🎯${NC}"
