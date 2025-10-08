#!/bin/bash

# Prompt the user for confirmation
read -p "This script will restart your system and enter the BIOS setup. Do you want to continue? (y/n) " confirm

# Check the user's response
if [[ $confirm =~ ^[Yy]$ ]]; then
    # Restart the system and enter the BIOS setup
    sudo systemctl reboot --firmware-setup
else
    echo "Script aborted."
    exit 1
fi
