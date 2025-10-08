#!/bin/bash

# HTML Content Extractor and Converter
# Extracts text from HTML and converts to DOCX and PDF
# Usage: ./convert_html.sh <input.html> [output_basename]

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Print professional banner
print_banner() {
    echo -e "${CYAN}"
    echo "╔═══════════════════════════════════════════════════╗"
    echo "║                                                   ║"
    echo "║     HTML → DOCX & PDF Converter Pro v2.0         ║"
    echo "║     Professional Document Extraction Tool        ║"
    echo "║                                                   ║"
    echo "╚═══════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Check dependencies
check_deps() {
    local missing=()
    
    command -v python3 >/dev/null 2>&1 || missing+=("python3")
    command -v pandoc >/dev/null 2>&1 || missing+=("pandoc")
    command -v libreoffice >/dev/null 2>&1 || missing+=("libreoffice")
    
    if [ ${#missing[@]} -gt 0 ]; then
        echo -e "${RED}❌ Missing dependencies: ${missing[*]}${NC}"
        echo ""
        echo -e "${YELLOW}Install with:${NC}"
        echo "  Ubuntu/Debian: sudo apt-get install python3 pandoc libreoffice"
        echo "  MacOS: brew install python3 pandoc libreoffice"
        exit 1
    fi
}

# Main script
if [ -z "$1" ]; then
    print_banner
    echo -e "${RED}Error: No input file provided${NC}"
    echo ""
    echo -e "${YELLOW}Usage:${NC}"
    echo "  $0 <input.html> [output_basename]"
    echo ""
    echo -e "${YELLOW}Example:${NC}"
    echo "  $0 MyProfile.wget MyDocument"
    echo "  $0 downloaded_document.html ProfileDoc"
    exit 1
fi

INPUT_FILE="$1"
BASENAME="${2:-converted_document}"
TEMP_CLEANED="${BASENAME}_temp.html"
OUTPUT_DOCX="${BASENAME}.docx"
OUTPUT_PDF="${BASENAME}.pdf"

print_banner

# Verify input file exists
if [ ! -f "$INPUT_FILE" ]; then
    echo -e "${RED}❌ Error: File '$INPUT_FILE' not found${NC}"
    exit 1
fi

echo -e "${BLUE}📄 Input file:${NC} $INPUT_FILE"
echo -e "${BLUE}📝 Output base:${NC} $BASENAME"
echo ""

# Step 1: Extract and clean content
echo -e "${YELLOW}[1/4]${NC} 🔍 Extracting content from HTML..."

python3 - "$INPUT_FILE" "$TEMP_CLEANED" <<'PYTHON_END'
import sys
import re
from html.parser import HTMLParser
from html import unescape

class ContentExtractor(HTMLParser):
    def __init__(self):
        super().__init__()
        self.content = []
        self.in_script = False
        self.in_style = False
        self.text_buffer = []
        
    def handle_starttag(self, tag, attrs):
        if tag in ['script', 'style', 'nav', 'header', 'footer']:
            if tag == 'script':
                self.in_script = True
            elif tag == 'style':
                self.in_style = True
        elif tag == 'p':
            self.content.append('\n<p>')
        elif tag in ['h1', 'h2', 'h3', 'h4', 'h5', 'h6']:
            self.content.append(f'\n<{tag}>')
        elif tag == 'br':
            self.content.append('<br/>')
        elif tag == 'li':
            self.content.append('\n<li>')
        elif tag in ['ul', 'ol']:
            self.content.append(f'\n<{tag}>')
        elif tag == 'strong' or tag == 'b':
            self.content.append('<strong>')
        elif tag == 'em' or tag == 'i':
            self.content.append('<em>')
        elif tag == 'table':
            self.content.append('\n<table border="1">')
        elif tag in ['tr', 'td', 'th']:
            self.content.append(f'<{tag}>')
            
    def handle_endtag(self, tag):
        if tag == 'script':
            self.in_script = False
        elif tag == 'style':
            self.in_style = False
        elif tag in ['p', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'li', 'ul', 'ol', 'table', 'tr', 'td', 'th']:
            self.content.append(f'</{tag}>')
        elif tag == 'strong' or tag == 'b':
            self.content.append('</strong>')
        elif tag == 'em' or tag == 'i':
            self.content.append('</em>')
            
    def handle_data(self, data):
        if not self.in_script and not self.in_style:
            text = data.strip()
            if text:
                # Clean up excessive whitespace
                text = re.sub(r'\s+', ' ', text)
                if len(text) > 1:
                    self.content.append(text)

try:
    # Read input HTML
    with open(sys.argv[1], 'r', encoding='utf-8', errors='ignore') as f:
        html = f.read()
    
    # Pre-clean HTML
    html = re.sub(r'<script[^>]*>.*?</script>', '', html, flags=re.DOTALL | re.IGNORECASE)
    html = re.sub(r'<style[^>]*>.*?</style>', '', html, flags=re.DOTALL | re.IGNORECASE)
    html = re.sub(r'<!--.*?-->', '', html, flags=re.DOTALL)
    
    # Extract content
    parser = ContentExtractor()
    parser.feed(html)
    
    # Build clean HTML document
    cleaned_content = ''.join(parser.content)
    
    output_html = f'''<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Extracted Document</title>
    <style>
        body {{
            font-family: 'Calibri', 'Arial', sans-serif;
            font-size: 11pt;
            line-height: 1.6;
            max-width: 800px;
            margin: 40px auto;
            padding: 20px;
            color: #333;
        }}
        h1 {{ font-size: 24pt; margin-top: 20px; margin-bottom: 10px; color: #2c3e50; }}
        h2 {{ font-size: 18pt; margin-top: 16px; margin-bottom: 8px; color: #34495e; }}
        h3 {{ font-size: 14pt; margin-top: 12px; margin-bottom: 6px; color: #34495e; }}
        p {{ margin: 10px 0; text-align: justify; }}
        ul, ol {{ margin: 10px 0; padding-left: 30px; }}
        li {{ margin: 5px 0; }}
        table {{ 
            width: 100%; 
            border-collapse: collapse; 
            margin: 20px 0;
        }}
        td, th {{ 
            border: 1px solid #ddd; 
            padding: 12px 8px; 
            text-align: left;
        }}
        th {{ 
            background-color: #f2f2f2; 
            font-weight: bold;
        }}
        strong {{ font-weight: bold; }}
        em {{ font-style: italic; }}
    </style>
</head>
<body>
{cleaned_content}
</body>
</html>'''
    
    # Write cleaned HTML
    with open(sys.argv[2], 'w', encoding='utf-8') as f:
        f.write(output_html)
    
    print("✓ Content extracted successfully")
    
except Exception as e:
    print(f"✗ Error: {e}")
    sys.exit(1)

PYTHON_END

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Content extraction failed${NC}"
    exit 1
fi

echo -e "${GREEN}   ✓ Content extracted and cleaned${NC}"
echo ""

# Step 2: Convert to DOCX
echo -e "${YELLOW}[2/4]${NC} 📝 Converting to Word document (DOCX)..."

pandoc "$TEMP_CLEANED" \
    -f html \
    -t docx \
    -o "$OUTPUT_DOCX" \
    --reference-doc=/dev/null \
    --standalone 2>/dev/null

if [ -f "$OUTPUT_DOCX" ] && [ -s "$OUTPUT_DOCX" ]; then
    DOCX_SIZE=$(du -h "$OUTPUT_DOCX" | cut -f1)
    echo -e "${GREEN}   ✓ Word document created: ${OUTPUT_DOCX} (${DOCX_SIZE})${NC}"
else
    echo -e "${RED}   ❌ DOCX conversion failed${NC}"
fi
echo ""

# Step 3: Convert DOCX to PDF
echo -e "${YELLOW}[3/4]${NC} 📄 Converting to PDF..."

libreoffice --headless --convert-to pdf --outdir "." "$OUTPUT_DOCX" >/dev/null 2>&1 &
LIBRE_PID=$!

# Show progress
for i in {1..10}; do
    if [ ! -f "$OUTPUT_PDF" ]; then
        echo -ne "${CYAN}   ⏳ Converting... ${i}0%\r${NC}"
        sleep 0.5
    else
        break
    fi
done

wait $LIBRE_PID

if [ -f "$OUTPUT_PDF" ] && [ -s "$OUTPUT_PDF" ]; then
    PDF_SIZE=$(du -h "$OUTPUT_PDF" | cut -f1)
    echo -e "${GREEN}   ✓ PDF created: ${OUTPUT_PDF} (${PDF_SIZE})          ${NC}"
else
    echo -e "${RED}   ❌ PDF conversion failed${NC}"
fi
echo ""

# Step 4: Summary
echo -e "${YELLOW}[4/4]${NC} 📊 Conversion Summary"
echo -e "${CYAN}════════════════════════════════════════════════════${NC}"

if [ -f "$OUTPUT_DOCX" ]; then
    echo -e "${GREEN}✓ DOCX:${NC} $OUTPUT_DOCX"
else
    echo -e "${RED}✗ DOCX: Failed${NC}"
fi

if [ -f "$OUTPUT_PDF" ]; then
    echo -e "${GREEN}✓ PDF:${NC}  $OUTPUT_PDF"
else
    echo -e "${RED}✗ PDF:  Failed${NC}"
fi

echo -e "${CYAN}════════════════════════════════════════════════════${NC}"
echo ""

# Cleanup
read -p "$(echo -e ${YELLOW}Remove temporary HTML file? [y/N]:${NC} )" -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -f "$TEMP_CLEANED"
    echo -e "${GREEN}✓ Cleaned up temporary files${NC}"
else
    echo -e "${YELLOW}ℹ Kept temporary file: $TEMP_CLEANED${NC}"
fi

echo ""
echo -e "${GREEN}🎉 Conversion complete! Your documents are ready.${NC}"
echo ""
