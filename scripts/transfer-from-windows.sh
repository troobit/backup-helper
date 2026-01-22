#!/bin/bash
# Complete Windows to Mac file transfer workflow
# Combines mount, copy, verify, and unmount into one script
# Usage: ./transfer-from-windows.sh [WINDOWS_IP] [SHARE_NAME] [WINDOWS_USER]

set -e

# Configuration
WINDOWS_IP="${1:-}"
SHARE_NAME="${2:-WindowsExport}"
WINDOWS_USER="${3:-}"
MOUNT_POINT="$HOME/WindowsShare"
DEST_DIR="$HOME/Documents/WindowsBackup"
LOG_FILE="$HOME/Documents/transfer-log-$(date +%Y%m%d-%H%M%S).txt"

echo "========================================" | tee "$LOG_FILE"
echo "  Windows to Mac File Transfer" | tee -a "$LOG_FILE"
echo "========================================" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"
echo "Started: $(date)" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# Interactive prompts if not provided
if [ -z "$WINDOWS_IP" ]; then
    echo "Enter Windows connection details:"
    echo ""
    read -p "Windows IP address: " WINDOWS_IP
fi

if [ -z "$WINDOWS_USER" ]; then
    read -p "Windows username: " WINDOWS_USER
fi

# Validate inputs
if [ -z "$WINDOWS_IP" ] || [ -z "$WINDOWS_USER" ]; then
    echo "Error: Windows IP and username are required"
    echo "Usage: $0 [WINDOWS_IP] [SHARE_NAME] [WINDOWS_USER]"
    exit 1
fi

echo "Configuration:" | tee -a "$LOG_FILE"
echo "  Windows IP:   $WINDOWS_IP" | tee -a "$LOG_FILE"
echo "  Share:        $SHARE_NAME" | tee -a "$LOG_FILE"
echo "  User:         $WINDOWS_USER" | tee -a "$LOG_FILE"
echo "  Mount point:  $MOUNT_POINT" | tee -a "$LOG_FILE"
echo "  Destination:  $DEST_DIR" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# ========================================
# STEP 1: Mount Windows Share
# ========================================
echo "--- Step 1: Mounting Windows Share ---" | tee -a "$LOG_FILE"

# Create mount point if needed
if [ ! -d "$MOUNT_POINT" ]; then
    mkdir -p "$MOUNT_POINT"
    echo "Created mount point: $MOUNT_POINT" | tee -a "$LOG_FILE"
fi

# Check if already mounted
if mount | grep -q "$MOUNT_POINT"; then
    echo "Share already mounted at $MOUNT_POINT" | tee -a "$LOG_FILE"
else
    echo "Mounting //$WINDOWS_IP/$SHARE_NAME..." | tee -a "$LOG_FILE"
    echo "Enter Windows password when prompted:"

    if mount_smbfs "//$WINDOWS_USER@$WINDOWS_IP/$SHARE_NAME" "$MOUNT_POINT"; then
        echo "Successfully mounted!" | tee -a "$LOG_FILE"
    else
        echo "Error: Failed to mount Windows share" | tee -a "$LOG_FILE"
        echo "Check:" | tee -a "$LOG_FILE"
        echo "  - Windows IP is correct" | tee -a "$LOG_FILE"
        echo "  - Share name is correct" | tee -a "$LOG_FILE"
        echo "  - Username and password are correct" | tee -a "$LOG_FILE"
        echo "  - Both devices are on the same network" | tee -a "$LOG_FILE"
        exit 1
    fi
fi

# Verify share has content
if [ -z "$(ls -A "$MOUNT_POINT" 2>/dev/null)" ]; then
    echo "Error: Windows share appears empty" | tee -a "$LOG_FILE"
    exit 1
fi

echo "" | tee -a "$LOG_FILE"

# ========================================
# STEP 2: Calculate and Confirm Transfer
# ========================================
echo "--- Step 2: Analyzing Source Data ---" | tee -a "$LOG_FILE"

TOTAL_SIZE=$(du -sh "$MOUNT_POINT" 2>/dev/null | cut -f1)
FILE_COUNT=$(find "$MOUNT_POINT" -type f 2>/dev/null | wc -l | tr -d ' ')

echo "Source contains: $TOTAL_SIZE in $FILE_COUNT files" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# List top-level folders
echo "Folders to transfer:" | tee -a "$LOG_FILE"
for dir in "$MOUNT_POINT"/*; do
    if [ -d "$dir" ]; then
        dirname=$(basename "$dir")
        dirsize=$(du -sh "$dir" 2>/dev/null | cut -f1)
        echo "  - $dirname ($dirsize)" | tee -a "$LOG_FILE"
    fi
done
echo "" | tee -a "$LOG_FILE"

# Confirm with user
read -p "Proceed with transfer? (y/n): " CONFIRM
if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
    echo "Transfer cancelled by user" | tee -a "$LOG_FILE"
    umount "$MOUNT_POINT" 2>/dev/null
    exit 0
fi

echo "" | tee -a "$LOG_FILE"

# ========================================
# STEP 3: Copy Files
# ========================================
echo "--- Step 3: Copying Files ---" | tee -a "$LOG_FILE"

# Create destination
mkdir -p "$DEST_DIR"

echo "Starting rsync transfer..." | tee -a "$LOG_FILE"
echo "This may take a while for large transfers." | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# Use rsync for reliable copy with progress
rsync -avh --progress "$MOUNT_POINT/" "$DEST_DIR/" 2>&1 | tee -a "$LOG_FILE"

RSYNC_EXIT=${PIPESTATUS[0]}

echo "" | tee -a "$LOG_FILE"

if [ $RSYNC_EXIT -eq 0 ]; then
    echo "File copy completed!" | tee -a "$LOG_FILE"
else
    echo "Warning: rsync exited with code $RSYNC_EXIT" | tee -a "$LOG_FILE"
    echo "Some files may not have transferred correctly." | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"

# ========================================
# STEP 4: Verify Transfer
# ========================================
echo "--- Step 4: Verifying Transfer ---" | tee -a "$LOG_FILE"

SOURCE_COUNT=$(find "$MOUNT_POINT" -type f 2>/dev/null | wc -l | tr -d ' ')
DEST_COUNT=$(find "$DEST_DIR" -type f 2>/dev/null | wc -l | tr -d ' ')

SOURCE_SIZE=$(du -sk "$MOUNT_POINT" 2>/dev/null | cut -f1)
DEST_SIZE=$(du -sk "$DEST_DIR" 2>/dev/null | cut -f1)

SOURCE_HR=$(du -sh "$MOUNT_POINT" 2>/dev/null | cut -f1)
DEST_HR=$(du -sh "$DEST_DIR" 2>/dev/null | cut -f1)

echo "File Count:" | tee -a "$LOG_FILE"
echo "  Source:      $SOURCE_COUNT files" | tee -a "$LOG_FILE"
echo "  Destination: $DEST_COUNT files" | tee -a "$LOG_FILE"

if [ "$SOURCE_COUNT" -eq "$DEST_COUNT" ]; then
    echo "  Status:      MATCH" | tee -a "$LOG_FILE"
    FILE_STATUS="PASS"
else
    echo "  Status:      MISMATCH" | tee -a "$LOG_FILE"
    FILE_STATUS="FAIL"
fi

echo "" | tee -a "$LOG_FILE"
echo "Total Size:" | tee -a "$LOG_FILE"
echo "  Source:      $SOURCE_HR" | tee -a "$LOG_FILE"
echo "  Destination: $DEST_HR" | tee -a "$LOG_FILE"

# Allow 0.5% tolerance
TOLERANCE=$((SOURCE_SIZE / 200))
SIZE_DIFF=$((SOURCE_SIZE - DEST_SIZE))
SIZE_DIFF_ABS=${SIZE_DIFF#-}

if [ "$SIZE_DIFF_ABS" -le "$TOLERANCE" ]; then
    echo "  Status:      MATCH" | tee -a "$LOG_FILE"
    SIZE_STATUS="PASS"
else
    echo "  Status:      MISMATCH" | tee -a "$LOG_FILE"
    SIZE_STATUS="FAIL"
fi

echo "" | tee -a "$LOG_FILE"

# ========================================
# STEP 5: Cleanup
# ========================================
echo "--- Step 5: Cleanup ---" | tee -a "$LOG_FILE"

read -p "Unmount Windows share? (y/n): " UNMOUNT
if [[ "$UNMOUNT" =~ ^[Yy]$ ]]; then
    if umount "$MOUNT_POINT" 2>/dev/null; then
        echo "Windows share unmounted" | tee -a "$LOG_FILE"
        rmdir "$MOUNT_POINT" 2>/dev/null
    else
        echo "Could not unmount - you may need to close applications using the share" | tee -a "$LOG_FILE"
    fi
else
    echo "Share left mounted at: $MOUNT_POINT" | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"

# ========================================
# SUMMARY
# ========================================
echo "========================================" | tee -a "$LOG_FILE"
echo "         TRANSFER COMPLETE" | tee -a "$LOG_FILE"
echo "========================================" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"
echo "Completed: $(date)" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"
echo "Files copied to: $DEST_DIR" | tee -a "$LOG_FILE"
echo "Log saved to:    $LOG_FILE" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

if [ "$FILE_STATUS" = "PASS" ] && [ "$SIZE_STATUS" = "PASS" ]; then
    echo "Verification: PASSED" | tee -a "$LOG_FILE"
    echo "" | tee -a "$LOG_FILE"
    echo "Your Windows files are now available at:" | tee -a "$LOG_FILE"
    echo "  $DEST_DIR" | tee -a "$LOG_FILE"

    # Open destination folder
    open "$DEST_DIR"
    exit 0
else
    echo "Verification: SOME ISSUES DETECTED" | tee -a "$LOG_FILE"
    echo "Review the log file for details." | tee -a "$LOG_FILE"
    echo "You may want to run the transfer again." | tee -a "$LOG_FILE"
    exit 1
fi
