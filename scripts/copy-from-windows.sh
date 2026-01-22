#!/bin/bash
# Copy files from mounted Windows share to Mac
# Usage: ./copy-from-windows.sh [DESTINATION]

set -e

SOURCE_DIR="$HOME/WindowsShare"
DEST_DIR="${1:-$HOME/Documents/WindowsBackup}"
LOG_FILE="$HOME/Documents/transfer-log-$(date +%Y%m%d-%H%M%S).txt"

echo "=== Windows to Mac File Transfer ==="
echo ""

# Check if source is mounted
if [ ! -d "$SOURCE_DIR" ]; then
    echo "Error: Mount point not found at $SOURCE_DIR"
    echo "Run mount-windows-share.sh first."
    exit 1
fi

if [ -z "$(ls -A "$SOURCE_DIR" 2>/dev/null)" ]; then
    echo "Error: Windows share appears empty at $SOURCE_DIR"
    echo "Verify the share is mounted correctly."
    exit 1
fi

# Create destination
mkdir -p "$DEST_DIR"

echo "Source: $SOURCE_DIR" | tee "$LOG_FILE"
echo "Destination: $DEST_DIR" | tee -a "$LOG_FILE"
echo "Log file: $LOG_FILE"
echo "Started: $(date)" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# Calculate total size
echo "Calculating transfer size..." | tee -a "$LOG_FILE"
TOTAL_SIZE=$(du -sh "$SOURCE_DIR" 2>/dev/null | cut -f1)
FILE_COUNT=$(find "$SOURCE_DIR" -type f 2>/dev/null | wc -l | tr -d ' ')
echo "Total: $TOTAL_SIZE in $FILE_COUNT files" | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# Confirm with user
read -p "Proceed with transfer? (y/n): " CONFIRM
if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
    echo "Transfer cancelled."
    exit 0
fi

echo "" | tee -a "$LOG_FILE"
echo "Starting transfer..." | tee -a "$LOG_FILE"
echo "" | tee -a "$LOG_FILE"

# Copy with rsync
rsync -avh --progress "$SOURCE_DIR/" "$DEST_DIR/" 2>&1 | tee -a "$LOG_FILE"

RSYNC_EXIT=$?

echo "" | tee -a "$LOG_FILE"

if [ $RSYNC_EXIT -eq 0 ]; then
    echo "=== Transfer Complete ===" | tee -a "$LOG_FILE"
    echo "Completed: $(date)" | tee -a "$LOG_FILE"
    echo "Files copied to: $DEST_DIR" | tee -a "$LOG_FILE"
    echo ""
    echo "Run verify-transfer.sh to verify integrity"

    # Open destination folder
    open "$DEST_DIR"
else
    echo "=== Transfer Failed or Incomplete ===" | tee -a "$LOG_FILE"
    echo "Exit code: $RSYNC_EXIT" | tee -a "$LOG_FILE"
    echo "Check log at: $LOG_FILE"
    exit 1
fi
