#!/bin/bash

# Check if xprintidle is installed
if ! command -v xprintidle &> /dev/null; then
    echo "Error: xprintidle is not installed. Please install it (e.g., sudo apt install xprintidle on Debian/Ubuntu)."
    exit 1
fi

# Check if script is run with sudo
if [ "$EUID" -ne 0 ]; then
    echo "This script must be run as root (use sudo)."
    exit 1
fi

# Set inactivity timeout (3 minutes = 180000 milliseconds)
IDLE_TIMEOUT=180000

# Function to check idle time
check_idle() {
    # Get idle time in milliseconds (time since last input)
    IDLE_TIME=$(xprintidle)
    if [ "$IDLE_TIME" -ge "$IDLE_TIMEOUT" ]; then
        echo "System has been idle for 3 minutes."
        return 1
    else
        echo "System is active (idle time: $((IDLE_TIME/1000)) seconds)."
        return 0
    fi
}

# Main loop
while true; do
    # Check idle time every 30 seconds to avoid excessive polling
    sleep 30

    # Check if system is idle
    if ! check_idle; then
        echo "Choose an action: [1] Restart, [2] Shutdown, [3] Cancel"
        # Display prompt for 10 seconds
        read -t 10 -n 1 choice
        case $choice in
            1)
                echo "Restarting the system..."
                reboot
                exit 0
                ;;
            2)
                echo "Shutting down the system..."
                poweroff
                exit 0
                ;;
            3)
                echo "Action cancelled. Continuing to monitor..."
                ;;
            *)
                echo "No valid choice made. Shutting down by default..."
                poweroff
                exit 0
                ;;
        esac
    fi
done
