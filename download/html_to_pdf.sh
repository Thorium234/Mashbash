#!/bin/bash

# Direct HTML to PDF Converter
# Downloads HTML document and converts directly to PDF
# Usage: ./html_to_pdf.sh <url> [output_name]

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Banner
echo -e "${CYAN}"
cat << "EOF"
╔════════════════════════════════════════╗
║   HTML to PDF Direct Converter v1.0   ║
║   Download → Extract → PDF             ║
╚════════════════════════════════════════╝
EOF
echo -e "${NC}"

# Check dependencies
check_dependencies() {
    local missing=()
    
    command -v curl >/dev/null 2>&1 || missing+=("curl")
    command -v python3 >/dev/null 2>&1 || missing+=("python3")
    command -v wkhtmltopdf >/dev/null 2>&1 || missing+=("wkhtmltopdf")
    
    if [ ${#missing[@]} -gt 0 ]; then
        echo -e "${RED}Missing: ${missing[*]}${NC}"
        echo ""
        echo "Install with:"
        echo "  Ubuntu/Debian: sudo apt-get install curl python3 wkhtmltopdf"
        echo "  MacOS: brew install curl python3 wkhtmltopdf"
        exit 1
    fi
}

# Usage
if [ -z "$1" ]; then
    echo -e "${RED}Error: No URL provided${NC}"
    echo ""
    echo "Usage: $0 <url> [output_name]"
    echo ""
    echo "Example:"
    echo "  $0 https://127.0.0.1:8000/document/12345/example MyDocument"
    exit 1
fi

URL="$1"
OUTPUT_NAME="${2:-document}"
RAW_HTML="${OUTPUT_NAME}_raw.html"
CLEAN_HTML="${OUTPUT_NAME}_clean.html"
OUTPUT_PDF="${OUTPUT_NAME}.pdf"

check_dependencies

echo -e "${YELLOW}Step 1/3:${NC} Downloading HTML..."
echo "URL: $URL"

curl -k -L -s -o "$RAW_HTML" \
    -H "User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" \
    -H "Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8" \
    "$URL"

if [ ! -f "$RAW_HTML" ] || [ ! -s "$RAW_HTML" ]; then
    echo -e "${RED}✗ Download failed${NC}"
    exit 1
fi

FILE_SIZE=$(du -h "$RAW_HTML" | cut -f1)
echo -e "${GREEN}✓ Downloaded: $FILE_SIZE${NC}"
echo ""

echo -e "${YELLOW}Step 2/3:${NC} Extracting content..."

python3 - "$RAW_HTML" "$CLEAN_HTML" <<'PYTHON_SCRIPT'
import sys
import re
from html.parser import HTMLParser

class PDFContentExtractor(HTMLParser):
    def __init__(self):
        super().__init__()
        self.content = []
        self.skip = False
        self.current_tag = None
        
    def handle_starttag(self, tag, attrs):
        # Skip unwanted elements
        if tag in ['script', 'style', 'nav', 'header', 'footer', 'aside', 'iframe']:
            self.skip = True
            return
            
        # Keep structure tags
        if tag in ['div', 'section', 'article', 'main']:
            self.content.append(f'<{tag}>')
        elif tag in ['p', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6']:
            self.content.append(f'\n<{tag}>')
        elif tag in ['ul', 'ol', 'li']:
            self.content.append(f'<{tag}>')
        elif tag in ['table', 'tr', 'td', 'th', 'thead', 'tbody']:
            self.content.append(f'<{tag}>')
        elif tag in ['strong', 'b']:
            self.content.append('<strong>')
        elif tag in ['em', 'i']:
            self.content.append('<em>')
        elif tag in ['br']:
            self.content.append('<br/>')
        elif tag == 'a':
            self.content.append('<span style="color: #0066cc;">')
            
    def handle_endtag(self, tag):
        if tag in ['script', 'style', 'nav', 'header', 'footer', 'aside', 'iframe']:
            self.skip = False
            return
            
        if tag in ['div', 'section', 'article', 'main', 'p', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'ul', 'ol', 'li', 'table', 'tr', 'td', 'th', 'thead', 'tbody']:
            self.content.append(f'</{tag}>')
        elif tag in ['strong', 'b']:
            self.content.append('</strong>')
        elif tag in ['em', 'i']:
            self.content.append('</em>')
        elif tag == 'a':
            self.content.append('</span>')
            
    def handle_data(self, data):
        if not self.skip:
            text = data.strip()
            if text and len(text) > 0:
                # Clean whitespace
                text = re.sub(r'\s+', ' ', text)
                self.content.append(text)

try:
    # Read HTML
    with open(sys.argv[1], 'r', encoding='utf-8', errors='ignore') as f:
        html = f.read()
    
    # Remove unwanted elements
    html = re.sub(r'<script[^>]*?>.*?</script>', '', html, flags=re.DOTALL | re.IGNORECASE)
    html = re.sub(r'<style[^>]*?>.*?</style>', '', html, flags=re.DOTALL | re.IGNORECASE)
    html = re.sub(r'<!--.*?-->', '', html, flags=re.DOTALL)
    html = re.sub(r'<noscript[^>]*?>.*?</noscript>', '', html, flags=re.DOTALL | re.IGNORECASE)
    
    # Extract content
    parser = PDFContentExtractor()
    parser.feed(html)
    
    # Build clean HTML for PDF
    clean_html = f'''<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Document</title>
    <style>
        * {{
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }}
        
        body {{
            font-family: 'Georgia', 'Times New Roman', serif;
            font-size: 12pt;
            line-height: 1.8;
            color: #333;
            padding: 40px 50px;
            max-width: 100%;
        }}
        
        h1 {{
            font-size: 28pt;
            font-weight: bold;
            margin: 30px 0 15px 0;
            color: #1a1a1a;
            page-break-after: avoid;
        }}
        
        h2 {{
            font-size: 22pt;
            font-weight: bold;
            margin: 25px 0 12px 0;
            color: #2c2c2c;
            page-break-after: avoid;
        }}
        
        h3 {{
            font-size: 18pt;
            font-weight: bold;
            margin: 20px 0 10px 0;
            color: #3d3d3d;
            page-break-after: avoid;
        }}
        
        h4, h5, h6 {{
            font-size: 14pt;
            font-weight: bold;
            margin: 15px 0 8px 0;
            color: #4d4d4d;
        }}
        
        p {{
            margin: 12px 0;
            text-align: justify;
            text-indent: 0;
        }}
        
        ul, ol {{
            margin: 15px 0 15px 25px;
            padding-left: 20px;
        }}
        
        li {{
            margin: 8px 0;
            line-height: 1.6;
        }}
        
        table {{
            width: 100%;
            border-collapse: collapse;
            margin: 20px 0;
            page-break-inside: avoid;
        }}
        
        th, td {{
            border: 1px solid #999;
            padding: 10px 12px;
            text-align: left;
            vertical-align: top;
        }}
        
        th {{
            background-color: #f0f0f0;
            font-weight: bold;
            color: #000;
        }}
        
        strong {{
            font-weight: bold;
            color: #000;
        }}
        
        em {{
            font-style: italic;
        }}
        
        div, section, article {{
            margin: 10px 0;
        }}
        
        /* Print optimization */
        @media print {{
            body {{
                padding: 20px;
            }}
            h1, h2, h3 {{
                page-break-after: avoid;
            }}
            table, figure {{
                page-break-inside: avoid;
            }}
        }}
    </style>
</head>
<body>
{''.join(parser.content)}
</body>
</html>'''
    
    # Write clean HTML
    with open(sys.argv[2], 'w', encoding='utf-8') as f:
        f.write(clean_html)
    
    print("Success")
    
except Exception as e:
    print(f"Error: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)
PYTHON_SCRIPT

if [ $? -ne 0 ]; then
    echo -e "${RED}✗ Content extraction failed${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Content extracted${NC}"
echo ""

echo -e "${YELLOW}Step 3/3:${NC} Converting to PDF..."

wkhtmltopdf \
    --quiet \
    --enable-local-file-access \
    --encoding UTF-8 \
    --page-size A4 \
    --margin-top 25mm \
    --margin-bottom 25mm \
    --margin-left 20mm \
    --margin-right 20mm \
    --print-media-type \
    --no-background \
    "$CLEAN_HTML" "$OUTPUT_PDF" 2>/dev/null

if [ -f "$OUTPUT_PDF" ] && [ -s "$OUTPUT_PDF" ]; then
    PDF_SIZE=$(du -h "$OUTPUT_PDF" | cut -f1)
    echo -e "${GREEN}✓ PDF created: $OUTPUT_PDF ($PDF_SIZE)${NC}"
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════${NC}"
    echo -e "${GREEN}✓ SUCCESS!${NC}"
    echo -e "   PDF: ${BLUE}$OUTPUT_PDF${NC}"
    echo -e "${CYAN}═══════════════════════════════════════${NC}"
else
    echo -e "${RED}✗ PDF conversion failed${NC}"
    exit 1
fi

echo ""
read -p "Remove temporary HTML files? [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -f "$RAW_HTML" "$CLEAN_HTML"
    echo -e "${GREEN}✓ Temporary files removed${NC}"
else
    echo -e "${YELLOW}Kept: $RAW_HTML, $CLEAN_HTML${NC}"
fi

echo ""
echo -e "${GREEN}Done! Your PDF is ready: $OUTPUT_PDF${NC}"
