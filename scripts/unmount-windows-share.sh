#!/bin/bash
# Unmount Windows SMB share
# Usage: ./unmount-windows-share.sh

MOUNT_POINT="$HOME/WindowsShare"

echo "=== Unmount Windows Share ==="
echo ""

# Check if mounted
if ! mount | grep -q "$MOUNT_POINT"; then
    echo "No share mounted at $MOUNT_POINT"
    exit 0
fi

echo "Unmounting $MOUNT_POINT..."

# Try normal unmount first
if umount "$MOUNT_POINT" 2>/dev/null; then
    echo "Successfully unmounted"
else
    echo "Normal unmount failed, trying force unmount..."
    if diskutil unmount force "$MOUNT_POINT" 2>/dev/null; then
        echo "Successfully force unmounted"
    else
        echo "Could not unmount. Close any applications using files from the share and try again."
        exit 1
    fi
fi

# Optionally remove mount point directory
read -p "Remove mount point directory? (y/n): " REMOVE
if [[ "$REMOVE" =~ ^[Yy]$ ]]; then
    rmdir "$MOUNT_POINT" 2>/dev/null && echo "Removed $MOUNT_POINT" || echo "Could not remove directory"
fi

echo ""
echo "Done!"
