#!/bin/bash

# Prompt for the PDF URL
echo "Enter the PDF link (e.g., https://www.automatictimetable.com/aScTimeTables_Manual_English.pdf):"
read url

# Check if URL is provided
if [ -z "$url" ]; then
    echo "Error: No URL entered. Exiting."
    exit 1
fi

# Extract the filename from the URL (optional, but makes the saved file name nicer)
filename=$(basename "$url")

# Download using wget (fallback to curl if wget fails)
if command -v wget &> /dev/null; then
    wget "$url" -O "$filename"
elif command -v curl &> /dev/null; then
    curl -L -o "$filename" "$url"
else
    echo "Error: Neither wget nor curl is installed. Install one with: sudo apt install wget (or curl)."
    exit 1
fi

# Check if download succeeded
if [ $? -eq 0 ]; then
    echo "Download complete! File saved as: $filename"
else
    echo "Error: Download failed. Check the URL or your internet connection."
fi
