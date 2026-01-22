#!/bin/bash
# Mount Windows SMB Share on Mac
# Usage: ./mount-windows-share.sh [WINDOWS_IP] [SHARE_NAME] [WINDOWS_USER]

set -e

# Configuration - can be overridden by arguments
WINDOWS_IP="${1:-}"
SHARE_NAME="${2:-WindowsExport}"
WINDOWS_USER="${3:-}"
MOUNT_POINT="$HOME/WindowsShare"

# Interactive prompts if not provided
if [ -z "$WINDOWS_IP" ]; then
    echo "=== Mount Windows SMB Share ==="
    echo ""
    read -p "Enter Windows IP address: " WINDOWS_IP
fi

if [ -z "$WINDOWS_USER" ]; then
    read -p "Enter Windows username: " WINDOWS_USER
fi

# Validate inputs
if [ -z "$WINDOWS_IP" ] || [ -z "$WINDOWS_USER" ]; then
    echo "Error: Windows IP and username are required"
    echo "Usage: $0 [WINDOWS_IP] [SHARE_NAME] [WINDOWS_USER]"
    exit 1
fi

# Create mount point if it doesn't exist
if [ ! -d "$MOUNT_POINT" ]; then
    mkdir -p "$MOUNT_POINT"
    echo "Created mount point: $MOUNT_POINT"
fi

# Check if already mounted
if mount | grep -q "$MOUNT_POINT"; then
    echo "Share already mounted at $MOUNT_POINT"
    open "$MOUNT_POINT"
    exit 0
fi

# Mount the share
echo ""
echo "Mounting //$WINDOWS_IP/$SHARE_NAME..."
echo "Enter Windows password when prompted:"
echo ""

mount_smbfs "//$WINDOWS_USER@$WINDOWS_IP/$SHARE_NAME" "$MOUNT_POINT"

if [ $? -eq 0 ]; then
    echo ""
    echo "Successfully mounted!"
    echo "Access files at: $MOUNT_POINT"
    echo ""
    open "$MOUNT_POINT"
else
    echo ""
    echo "Failed to mount. Check:"
    echo "  - Windows IP address is correct ($WINDOWS_IP)"
    echo "  - Share name is correct ($SHARE_NAME)"
    echo "  - Windows username and password are correct"
    echo "  - Both devices are on the same network"
    echo "  - Windows file sharing is enabled"
    exit 1
fi
