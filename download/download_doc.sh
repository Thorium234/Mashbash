#!/bin/bash

# Document Download Test Script
# Usage: ./download_doc.sh <url> [output_filename]

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if URL is provided
if [ -z "$1" ]; then
    echo -e "${RED}Error: No URL provided${NC}"
    echo "Usage: $0 <url> [output_filename]"
    echo "Example: $0 https://127.0.0.1:8000/document/320338891/example-Profile-Template output.docx"
    exit 1
fi

URL="$1"
OUTPUT_FILE="${2:-downloaded_document.html}"

echo -e "${YELLOW}Starting download test...${NC}"
echo "Target URL: $URL"
echo "Output file: $OUTPUT_FILE"
echo ""

# Method 1: Direct curl download
echo -e "${YELLOW}[Test 1] Attempting direct download with curl...${NC}"
curl -k -L -o "${OUTPUT_FILE}" \
    -H "User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" \
    -H "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8" \
    "${URL}" 2>/dev/null

if [ -s "${OUTPUT_FILE}" ]; then
    FILE_SIZE=$(wc -c < "${OUTPUT_FILE}")
    echo -e "${GREEN}✓ Download successful! File size: ${FILE_SIZE} bytes${NC}"
    
    # Check if it's HTML (likely a login/subscribe page) or actual document
    if grep -q "<!DOCTYPE\|<html" "${OUTPUT_FILE}" 2>/dev/null; then
        echo -e "${YELLOW}⚠ Warning: Downloaded content appears to be HTML (possibly a redirect/login page)${NC}"
    else
        echo -e "${GREEN}✓ Content appears to be a document${NC}"
    fi
else
    echo -e "${RED}✗ Download failed or file is empty${NC}"
fi

echo ""

# Method 2: Verbose curl to see headers and response
echo -e "${YELLOW}[Test 2] Checking server response headers...${NC}"
RESPONSE=$(curl -k -L -I -s \
    -H "User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" \
    "${URL}")

echo "$RESPONSE" | head -20
echo ""

# Check for authentication requirements
if echo "$RESPONSE" | grep -qi "401\|403\|login\|unauthorized"; then
    echo -e "${GREEN}✓ Good! Server appears to require authentication${NC}"
else
    echo -e "${RED}⚠ Warning: No clear authentication requirement detected${NC}"
fi

# Method 3: Try with wget
echo -e "${YELLOW}[Test 3] Attempting download with wget...${NC}"
wget --no-check-certificate -q -O "${OUTPUT_FILE}.wget" \
    --user-agent="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" \
    "${URL}" 2>&1

if [ -s "${OUTPUT_FILE}.wget" ]; then
    WGET_SIZE=$(wc -c < "${OUTPUT_FILE}.wget")
    echo -e "${RED}⚠ wget download successful! File size: ${WGET_SIZE} bytes${NC}"
    echo -e "${RED}⚠ This means documents can be downloaded without authentication!${NC}"
else
    echo -e "${GREEN}✓ wget download blocked${NC}"
    rm -f "${OUTPUT_FILE}.wget"
fi

echo ""
echo -e "${YELLOW}=== Test Summary ===${NC}"
echo "If files were downloaded successfully without authentication,"
echo "you need to implement access control before production!"
echo ""
echo "Recommended security measures:"
echo "1. Implement session-based authentication"
echo "2. Check subscription status on every document request"
echo "3. Use middleware to protect document routes"
echo "4. Consider serving documents through a protected endpoint"
echo "5. Add CSRF tokens for authenticated requests"

# Cleanup option
read -p "Remove downloaded test files? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -f "${OUTPUT_FILE}" "${OUTPUT_FILE}.wget"
    echo "Test files removed."
fi
