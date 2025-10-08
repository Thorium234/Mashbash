#!/bin/bash

# Check if the system is connected to the internet
if ping -q -c 1 -W 1 8.8.8.8 &> /dev/null; then
  echo "Internet connection detected."

  # Check for updates
  echo "Checking for updates..."
  sudo apt update

  # Prompt the user to accept or decline updates
  read -p "Do you want to install the available updates? (y/n) " update_choice

  if [ "$update_choice" == "y" ]; then
    echo "Installing updates..."
    sudo apt full-upgrade -y
    echo "Updates installed."
  else
    echo "Update process cancelled."
  fi
else
  echo "No internet connection detected."
fi
